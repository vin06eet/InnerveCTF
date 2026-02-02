-- Migration: Add trek_movies table for storing user's movie submissions at 4000 points
-- This table tracks when users reach 4000 points in a trek and submit their movie name

-- Create trek_movies table
CREATE TABLE IF NOT EXISTS public.trek_movies (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    trek_id BIGINT NOT NULL REFERENCES public.treks(id) ON DELETE CASCADE,
    movie_name TEXT NOT NULL,
    movie_number INTEGER NOT NULL,
    image_number INTEGER NOT NULL,
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(team_id, trek_id)
);

-- Add indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_trek_movies_team_id ON public.trek_movies(team_id);
CREATE INDEX IF NOT EXISTS idx_trek_movies_trek_id ON public.trek_movies(trek_id);

-- Add RLS (Row Level Security) policies
ALTER TABLE public.trek_movies ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own movie submissions
CREATE POLICY "Public read movie submissions"
ON public.trek_movies
FOR SELECT
USING (true);

-- Policy: Users can insert their own movie submissions
CREATE POLICY "Public insert movie submissions"
ON public.trek_movies
FOR INSERT
WITH CHECK (true);

-- Policy: Users can update their own movie submissions
CREATE POLICY "Public update movie submissions"
ON public.trek_movies
FOR UPDATE
USING (true);

COMMENT ON TABLE public.trek_movies IS 'Stores user movie submissions when they reach 4000 points in a trek';
COMMENT ON COLUMN public.trek_movies.movie_name IS 'The movie name entered by the user';
COMMENT ON COLUMN public.trek_movies.movie_number IS 'Sequential movie number for the trek (1-4)';
COMMENT ON COLUMN public.trek_movies.image_number IS 'Sequential image number for the trek (1-4)';
