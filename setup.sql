-- Already applied to the live Supabase project. Kept for reference.
-- Staff who can edit are listed in the public.editors table.
-- NU-Q Admissions inventory: run this once in Supabase > SQL Editor.

create table if not exists public.docs (
  path text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.ledger (
  id bigint generated always as identity primary key,
  seq bigint not null,
  data jsonb not null,
  created_at timestamptz not null default now()
);
create index if not exists ledger_seq on public.ledger (seq);

alter table public.docs enable row level security;
alter table public.ledger enable row level security;

-- Anyone with the link can see stock. Only signed-in staff can change it.
drop policy if exists "docs read" on public.docs;
create policy "docs read" on public.docs for select to anon, authenticated using (true);
drop policy if exists "docs write" on public.docs;
create policy "docs write" on public.docs for insert to authenticated with check (true);
drop policy if exists "docs update" on public.docs;
create policy "docs update" on public.docs for update to authenticated using (true) with check (true);

-- History (who took what) is visible to signed-in staff only.
drop policy if exists "ledger read" on public.ledger;
create policy "ledger read" on public.ledger for select to authenticated using (true);
drop policy if exists "ledger write" on public.ledger;
create policy "ledger write" on public.ledger for insert to authenticated with check (true);

-- One take-out or add: updates stock and history together, so two people
-- clicking at the same moment can't overwrite each other.
create or replace function public.apply_move(entry jsonb, deltas jsonb)
returns bigint language plpgsql security invoker as $$
declare cur jsonb; k text; v numeric; nv numeric; nid bigint;
begin
  if auth.role() <> 'authenticated' then
    raise exception 'Sign in to make changes.';
  end if;
  insert into public.docs(path, data) values ('state/stock', '{"q":{}}') on conflict do nothing;
  select coalesce(data->'q', '{}'::jsonb) into cur from public.docs where path = 'state/stock' for update;
  for k, v in select key, value::numeric from jsonb_each_text(deltas) loop
    nv := coalesce((cur->>k)::numeric, 0) + v;
    if nv < 0 then
      raise exception 'Not enough left there. Someone may have just taken some. Refresh and try again.';
    end if;
    cur := jsonb_set(cur, array[k], to_jsonb(nv));
  end loop;
  update public.docs set data = jsonb_build_object('q', cur), updated_at = now() where path = 'state/stock';
  insert into public.ledger(seq, data) values ((entry->>'seq')::bigint, entry) returning id into nid;
  return nid;
end $$;
grant execute on function public.apply_move(jsonb, jsonb) to authenticated;

-- Live updates for everyone viewing the page.
do $$ begin
  begin alter publication supabase_realtime add table public.docs; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.ledger; exception when duplicate_object then null; end;
end $$;
