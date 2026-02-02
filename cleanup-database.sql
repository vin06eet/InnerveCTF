-- Cleanup Script for InnerveCTF Database
-- Run this FIRST in Supabase SQL Editor before running database-schema.sql

-- Drop RLS policies first
DROP POLICY IF EXISTS "Enable read access for all users" ON public.users;
DROP POLICY IF EXISTS "Enable insert for all users" ON public.users;
DROP POLICY IF EXISTS "Enable read access for all treks" ON public.treks;
DROP POLICY IF EXISTS "Enable read access for all leagues" ON public.leagues;
DROP POLICY IF EXISTS "Enable read access for all questions" ON public.questions;
DROP POLICY IF EXISTS "Enable all access for team_progress" ON public.team_progress;
DROP POLICY IF EXISTS "Enable all access for trek_progress" ON public.trek_progress;
DROP POLICY IF EXISTS "Enable read access for leaderboard" ON public.leaderboard;
DROP POLICY IF EXISTS "Enable insert/update for leaderboard" ON public.leaderboard;

-- Drop function
DROP FUNCTION IF EXISTS update_team_score(BIGINT, BIGINT, INTEGER);

-- Drop indexes
DROP INDEX IF EXISTS idx_questions_trek;
DROP INDEX IF EXISTS idx_questions_league;
DROP INDEX IF EXISTS idx_leagues_trek;
DROP INDEX IF EXISTS idx_progress_team;
DROP INDEX IF EXISTS idx_progress_question;
DROP INDEX IF EXISTS idx_trek_progress_team;
DROP INDEX IF EXISTS idx_trek_progress_trek;
DROP INDEX IF EXISTS idx_leaderboard_score;

-- Drop tables (in reverse order of dependencies)
DROP TABLE IF EXISTS public.leaderboard CASCADE;
DROP TABLE IF EXISTS public.trek_progress CASCADE;
DROP TABLE IF EXISTS public.team_progress CASCADE;
DROP TABLE IF EXISTS public.questions CASCADE;
DROP TABLE IF EXISTS public.leagues CASCADE;
DROP TABLE IF EXISTS public.treks CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- Confirm cleanup
SELECT 'Database cleanup complete! Now run database-schema.sql' AS status;
