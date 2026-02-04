-- Migration: Add character_reveals table for storing the final character reveal per trek
-- Run this in Supabase SQL Editor

-- Create character_reveals table
CREATE TABLE IF NOT EXISTS public.character_reveals (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    character_name TEXT NOT NULL,
    revealed_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(team_id, trek_id)
);

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_character_reveals_team_id ON public.character_reveals(team_id);
CREATE INDEX IF NOT EXISTS idx_character_reveals_trek_id ON public.character_reveals(trek_id);

-- Enable Row Level Security
ALTER TABLE public.character_reveals ENABLE ROW LEVEL SECURITY;

-- RLS Policies - Allow public access (authenticated users)
CREATE POLICY "Users can view their own character reveals"
ON public.character_reveals
FOR SELECT
USING (true);

CREATE POLICY "Users can insert their own character reveals"
ON public.character_reveals
FOR INSERT
WITH CHECK (true);

-- Comments
COMMENT ON TABLE public.character_reveals IS 'Stores the final character reveal when users unlock all 4 movies for each trek';
COMMENT ON COLUMN public.character_reveals.character_name IS 'The character name revealed (e.g., Cillian Murphy for Movies, Sherlock Holmes for Dev)';
COMMENT ON COLUMN public.character_reveals.trek_id IS 'The trek this reveal belongs to';
COMMENT ON COLUMN public.character_reveals.revealed_at IS 'Timestamp when the character was revealed';
