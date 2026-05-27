create table if not exists public.proof_records (
  id text primary key,
  event_id text not null,
  user_id text not null,
  mission_id text not null,
  proof_type text not null,
  proof_timestamp timestamptz not null,
  location text not null,
  xp_earned integer not null,
  validator text not null,
  status text not null,
  evidence_label text not null,
  storage jsonb not null,
  media_storage jsonb,
  chain_anchor jsonb,
  badge_id text,
  created_at timestamptz not null default now()
);

alter table public.proof_records
  add column if not exists chain_anchor jsonb;

create index if not exists proof_records_user_id_idx on public.proof_records (user_id);
create index if not exists proof_records_event_id_idx on public.proof_records (event_id);
create index if not exists proof_records_mission_id_idx on public.proof_records (mission_id);
create index if not exists proof_records_created_at_idx on public.proof_records (created_at desc);

alter table public.proof_records enable row level security;

drop policy if exists "Public can read proof receipts" on public.proof_records;

create policy "Public can read proof receipts"
  on public.proof_records
  for select
  using (true);

create table if not exists public.user_profiles (
  id text primary key,
  privy_user_id text,
  wallet_address text,
  handle text unique not null,
  display_name text not null,
  user_tag text unique not null,
  bio text,
  avatar text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists user_profiles_wallet_address_idx on public.user_profiles (wallet_address);
create index if not exists user_profiles_user_tag_idx on public.user_profiles (user_tag);

alter table public.user_profiles enable row level security;

drop policy if exists "Public can read user profiles" on public.user_profiles;

create policy "Public can read user profiles"
  on public.user_profiles
  for select
  using (true);

create table if not exists public.community_events (
  id text primary key,
  slug text unique not null,
  title text not null,
  description text not null,
  location text not null,
  start_date date not null,
  end_date date not null,
  organizer_id text not null,
  organizer_name text not null,
  category text not null,
  max_attendees integer not null default 100,
  color text not null default 'var(--color-pastel-purple)',
  emoji text not null default '🎟️',
  status text not null default 'published',
  visibility text not null default 'public',
  missions jsonb not null default '[]'::jsonb,
  share_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists community_events_slug_idx on public.community_events (slug);
create index if not exists community_events_start_date_idx on public.community_events (start_date);
create index if not exists community_events_status_idx on public.community_events (status);

alter table public.community_events enable row level security;

drop policy if exists "Public can read published events" on public.community_events;

create policy "Public can read published events"
  on public.community_events
  for select
  using (status = 'published');

create table if not exists public.event_registrations (
  id text primary key,
  event_id text not null references public.community_events(id) on delete cascade,
  user_id text not null,
  status text not null default 'registered',
  source text not null default 'web',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(event_id, user_id)
);

create index if not exists event_registrations_event_id_idx on public.event_registrations (event_id);
create index if not exists event_registrations_user_id_idx on public.event_registrations (user_id);

alter table public.event_registrations enable row level security;

drop policy if exists "Public can read event registration counts" on public.event_registrations;

create policy "Public can read event registration counts"
  on public.event_registrations
  for select
  using (true);

create table if not exists public.user_connections (
  id text primary key,
  event_id text references public.community_events(id) on delete set null,
  requester_user_id text not null,
  target_user_id text not null,
  target_user_tag text not null,
  proof_record_id text,
  created_at timestamptz not null default now(),
  unique(event_id, requester_user_id, target_user_id)
);

create index if not exists user_connections_requester_idx on public.user_connections (requester_user_id);
create index if not exists user_connections_target_idx on public.user_connections (target_user_id);
create index if not exists user_connections_event_id_idx on public.user_connections (event_id);

alter table public.user_connections enable row level security;

drop policy if exists "Public can read user connections" on public.user_connections;

create policy "Public can read user connections"
  on public.user_connections
  for select
  using (true);

-- ProofPlay X Cup football prediction schema.
-- Legacy proof_records/community_events tables remain for migration safety, but the new product should use these tables.

create table if not exists public.clans (
  id text primary key,
  name text unique not null,
  logo text,
  creator_user_id text not null,
  invite_code text unique not null,
  created_at timestamptz not null default now()
);

create table if not exists public.clan_memberships (
  id text primary key,
  user_id text not null,
  clan_id text not null references public.clans(id) on delete cascade,
  status text not null default 'active',
  joined_at timestamptz not null default now(),
  unique(user_id, clan_id)
);

create table if not exists public.game_events (
  id text primary key,
  team_a text not null,
  team_b text not null,
  title text not null,
  competition text not null,
  start_time timestamptz not null,
  close_time timestamptz not null,
  status text not null default 'OPEN',
  image text,
  has_nft_reward boolean not null default false,
  reward_config jsonb not null default '{}'::jsonb,
  created_by text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists game_events_start_time_idx on public.game_events (start_time);
create index if not exists game_events_status_idx on public.game_events (status);

create table if not exists public.markets (
  id text primary key,
  game_event_id text not null references public.game_events(id) on delete cascade,
  title text not null,
  category text not null,
  type text not null check (type in ('YES_NO', 'MULTI_CHOICE')),
  options jsonb not null default '[]'::jsonb,
  min_stake numeric(18, 6) not null default 0,
  max_stake numeric(18, 6),
  status text not null default 'OPEN',
  close_time timestamptz not null,
  winning_option_id text,
  total_pool numeric(18, 6) not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists markets_game_event_id_idx on public.markets (game_event_id);
create index if not exists markets_status_idx on public.markets (status);

create table if not exists public.predictions (
  id text primary key,
  user_id text not null,
  game_event_id text not null references public.game_events(id) on delete cascade,
  market_id text not null references public.markets(id) on delete cascade,
  option_id text not null,
  amount_usdt numeric(18, 6) not null check (amount_usdt > 0),
  tx_hash text,
  status text not null default 'ACTIVE',
  is_correct boolean,
  points_earned integer not null default 0 check (points_earned in (0, 1)),
  claimed boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists predictions_user_id_idx on public.predictions (user_id);
create index if not exists predictions_game_event_id_idx on public.predictions (game_event_id);
create index if not exists predictions_market_id_idx on public.predictions (market_id);

create table if not exists public.game_leaderboards (
  id text primary key,
  game_event_id text not null references public.game_events(id) on delete cascade,
  user_id text not null,
  points integer not null default 0,
  total_predictions integer not null default 0,
  correct_predictions integer not null default 0,
  rank integer,
  updated_at timestamptz not null default now(),
  unique(game_event_id, user_id)
);

create table if not exists public.clan_game_leaderboards (
  id text primary key,
  game_event_id text not null references public.game_events(id) on delete cascade,
  clan_id text not null references public.clans(id) on delete cascade,
  top_five_member_ids jsonb not null default '[]'::jsonb,
  score integer not null default 0,
  rank integer,
  updated_at timestamptz not null default now(),
  unique(game_event_id, clan_id)
);

create table if not exists public.nft_rewards (
  id text primary key,
  game_event_id text not null references public.game_events(id) on delete cascade,
  reward_type text not null,
  name text not null,
  metadata_uri text not null,
  eligible_rank_start integer not null,
  eligible_rank_end integer not null,
  clan_reward boolean not null default false,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

alter table public.clans enable row level security;
alter table public.clan_memberships enable row level security;
alter table public.game_events enable row level security;
alter table public.markets enable row level security;
alter table public.predictions enable row level security;
alter table public.game_leaderboards enable row level security;
alter table public.clan_game_leaderboards enable row level security;
alter table public.nft_rewards enable row level security;

drop policy if exists "Public can read clans" on public.clans;
create policy "Public can read clans" on public.clans for select using (true);

drop policy if exists "Public can read game events" on public.game_events;
create policy "Public can read game events" on public.game_events for select using (true);

drop policy if exists "Public can read markets" on public.markets;
create policy "Public can read markets" on public.markets for select using (true);

drop policy if exists "Public can read leaderboards" on public.game_leaderboards;
create policy "Public can read leaderboards" on public.game_leaderboards for select using (true);

drop policy if exists "Public can read clan leaderboards" on public.clan_game_leaderboards;
create policy "Public can read clan leaderboards" on public.clan_game_leaderboards for select using (true);

drop policy if exists "Public can read nft rewards" on public.nft_rewards;
create policy "Public can read nft rewards" on public.nft_rewards for select using (true);
