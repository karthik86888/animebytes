-- Supabase migration: Create user_profiles table for user profile data

create table if not exists user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()),
  updated_at timestamp with time zone default timezone('utc'::text, now())
);

-- Automatically update updated_at on row update
create or replace function moddatetime()
returns trigger as $$
begin
  NEW.updated_at = now();
  return NEW;
end;
$$ language plpgsql;

create trigger handle_updated_at
before update on user_profiles
for each row
execute procedure moddatetime();
