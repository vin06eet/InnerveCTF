-- Supabase Function: Validate Movie Name (Secure Backend Validation)
-- Run this in Supabase SQL Editor
-- This prevents movie answers from being visible in frontend code

CREATE OR REPLACE FUNCTION public.validate_movie_name(
  p_trek_name TEXT,
  p_movie_name TEXT
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  normalized_input TEXT;
  is_valid BOOLEAN := FALSE;
  v_trek_id BIGINT;
BEGIN
  -- Normalize input (lowercase, remove non-alphanumeric)
  normalized_input := LOWER(REGEXP_REPLACE(p_movie_name, '[^a-zA-Z0-9]', '', 'g'));
  
  -- Get trek_id
  SELECT id INTO v_trek_id
  FROM public.treks
  WHERE LOWER(name) = LOWER(p_trek_name)
  LIMIT 1;
  
  -- Validate based on trek (case-insensitive, normalized comparison)
  CASE LOWER(p_trek_name)
    WHEN 'dev' THEN
      is_valid := normalized_input IN ('thedarkknight', 'darkknight');
    WHEN 'dsa' THEN
      is_valid := normalized_input = 'dunkirk';
    WHEN 'ml' THEN
      is_valid := normalized_input = 'sunshine';
    WHEN 'systems' THEN
      is_valid := normalized_input = 'inception';
    ELSE
      is_valid := FALSE;
  END CASE;
  
  -- Return result as JSON
  RETURN json_build_object(
    'valid', is_valid,
    'trek_id', v_trek_id,
    'trek_name', p_trek_name
  );
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION public.validate_movie_name(TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_movie_name(TEXT, TEXT) TO anon;

-- Test the function (optional - remove in production)
-- SELECT public.validate_movie_name('dev', 'The Dark Knight');
-- SELECT public.validate_movie_name('ml', 'sunshine');
-- SELECT public.validate_movie_name('systems', 'wrong answer');

COMMENT ON FUNCTION public.validate_movie_name IS 'Securely validates movie names on the backend to prevent answer exposure in frontend code';
