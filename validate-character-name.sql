-- Supabase Function: Validate Character Name (For Final Mystery)
-- Run this in Supabase SQL Editor
-- Validates the final character reveal answer securely on backend

CREATE OR REPLACE FUNCTION public.validate_character_name(
  p_trek_name TEXT,
  p_character_name TEXT
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  normalized_input TEXT;
  is_valid BOOLEAN := FALSE;
  v_trek_id BIGINT;
  expected_character TEXT;
BEGIN
  -- Normalize input (lowercase, remove non-alphanumeric)
  normalized_input := LOWER(REGEXP_REPLACE(p_character_name, '[^a-zA-Z0-9]', '', 'g'));
  
  -- Get trek_id
  SELECT id INTO v_trek_id
  FROM public.treks
  WHERE LOWER(name) = LOWER(p_trek_name)
  LIMIT 1;
  
  -- FINAL MYSTERY ONLY: Character validation for when all 4 trek movies are unlocked
  -- This is NOT per-trek, only for the final "Common Thread" mystery
  -- The common character across all 4 movies is Cillian Murphy
  expected_character := 'Cillian Murphy';
  is_valid := normalized_input = 'cillianmurphy';
  
  -- Return result as JSON
  RETURN json_build_object(
    'valid', is_valid,
    'trek_id', v_trek_id,
    'trek_name', p_trek_name,
    'character_name', expected_character
  );
END;
$$;

-- Grant execute permission
GRANT EXECUTE ON FUNCTION public.validate_character_name(TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_character_name(TEXT, TEXT) TO anon;

-- Test the function (optional)
-- SELECT public.validate_character_name('movies', 'Cillian Murphy');

COMMENT ON FUNCTION public.validate_character_name IS 'Validates the FINAL mystery character (Cillian Murphy) after all 4 trek movies are unlocked';
