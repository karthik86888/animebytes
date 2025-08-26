-- Migration: Add streak columns to user_profiles
alter table user_profiles
add column if not exists daily_streak integer default 0,
add column if not exists longest_streak integer default 0,
add column if not exists last_streak_date date;
