-- ========================= CTF TEAMS TABLE =========================
CREATE TABLE IF NOT EXISTS teams (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  team_name VARCHAR(50) UNIQUE NOT NULL,
  team_leader_email VARCHAR(255) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT TRUE,
  total_score INTEGER DEFAULT 0,
  last_login TIMESTAMP WITH TIME ZONE
);

-- ========================= QUESTIONS TABLE =========================
CREATE TABLE IF NOT EXISTS questions (
  id SERIAL PRIMARY KEY,
  track VARCHAR(20) NOT NULL CHECK (track IN ('dsa', 'ml', 'systems', 'dev')),
  difficulty VARCHAR(10) NOT NULL CHECK (difficulty IN ('bronze', 'silver', 'gold')),
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  answer TEXT NOT NULL, -- Store the correct answer
  points INTEGER NOT NULL DEFAULT 0,
  hints TEXT[], -- Array of hints
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  order_index INTEGER DEFAULT 1, -- For ordering questions within track/difficulty
  UNIQUE(track, difficulty, order_index)
);

-- ========================= TEAM PROGRESS TABLE =========================
CREATE TABLE IF NOT EXISTS team_progress (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  question_id INTEGER REFERENCES questions(id) ON DELETE CASCADE,
  is_solved BOOLEAN DEFAULT FALSE,
  attempts INTEGER DEFAULT 0,
  points_earned INTEGER DEFAULT 0,
  solved_at TIMESTAMP WITH TIME ZONE,
  last_attempt_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  submitted_answer TEXT, -- Store last submitted answer
  UNIQUE(team_id, question_id)
);

-- ========================= FUNCTIONS =========================

-- Enable pgcrypto extension for password hashing
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Function to register new team
CREATE OR REPLACE FUNCTION register_team(
  p_team_name TEXT, 
  p_team_leader_email TEXT, 
  p_password TEXT
)
RETURNS TABLE(team_id UUID, success BOOLEAN, message TEXT) AS $$
DECLARE
  new_team_id UUID;
  password_hash TEXT;
BEGIN
  -- Validation
  IF LENGTH(p_team_name) < 3 OR LENGTH(p_team_name) > 50 THEN
    RETURN QUERY SELECT NULL::UUID, FALSE, 'Team name must be between 3 and 50 characters';
    RETURN;
  END IF;
  
  IF LENGTH(p_password) < 6 THEN
    RETURN QUERY SELECT NULL::UUID, FALSE, 'Password must be at least 6 characters';
    RETURN;
  END IF;
  
  -- Check if team name already exists
  IF EXISTS (SELECT 1 FROM teams WHERE LOWER(team_name) = LOWER(p_team_name)) THEN
    RETURN QUERY SELECT NULL::UUID, FALSE, 'Team name already exists';
    RETURN;
  END IF;
  
  -- Check if email already exists
  IF EXISTS (SELECT 1 FROM teams WHERE LOWER(team_leader_email) = LOWER(p_team_leader_email)) THEN
    RETURN QUERY SELECT NULL::UUID, FALSE, 'Email already registered';
    RETURN;
  END IF;
  
  -- Generate password hash
  password_hash := crypt(p_password, gen_salt('bf', 10));
  
  -- Insert new team
  INSERT INTO teams (team_name, team_leader_email, password_hash)
  VALUES (p_team_name, p_team_leader_email, password_hash)
  RETURNING id INTO new_team_id;
  
  RETURN QUERY SELECT new_team_id, TRUE, 'Team registered successfully';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to authenticate team
CREATE OR REPLACE FUNCTION authenticate_team(p_email TEXT, p_password TEXT)
RETURNS TABLE(team_id UUID, team_name TEXT, success BOOLEAN, message TEXT) AS $$
DECLARE
  team_record RECORD;
BEGIN
  -- Get team record
  SELECT t.id, t.team_name, t.password_hash, t.is_active INTO team_record
  FROM teams t 
  WHERE LOWER(t.team_leader_email) = LOWER(p_email);
  
  -- Check if team exists
  IF team_record.id IS NULL THEN
    RETURN QUERY SELECT NULL::UUID, NULL::TEXT, FALSE, 'Invalid email or password';
    RETURN;
  END IF;
  
  -- Check if team is active
  IF team_record.is_active = FALSE THEN
    RETURN QUERY SELECT NULL::UUID, NULL::TEXT, FALSE, 'Team account is disabled';
    RETURN;
  END IF;
  
  -- Verify password
  IF team_record.password_hash = crypt(p_password, team_record.password_hash) THEN
    -- Update last login
    UPDATE teams SET last_login = NOW() WHERE id = team_record.id;
    
    RETURN QUERY SELECT team_record.id, team_record.team_name, TRUE, 'Login successful';
  ELSE
    RETURN QUERY SELECT NULL::UUID, NULL::TEXT, FALSE, 'Invalid email or password';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to add a new question
CREATE OR REPLACE FUNCTION add_question(
  p_track TEXT,
  p_difficulty TEXT,
  p_title TEXT,
  p_description TEXT,
  p_answer TEXT,
  p_points INTEGER,
  p_hints TEXT[] DEFAULT NULL,
  p_order_index INTEGER DEFAULT NULL
)
RETURNS TABLE(question_id INTEGER, success BOOLEAN, message TEXT) AS $$
DECLARE
  new_question_id INTEGER;
  max_order INTEGER;
BEGIN
  -- Validate track
  IF p_track NOT IN ('dsa', 'ml', 'systems', 'dev') THEN
    RETURN QUERY SELECT NULL::INTEGER, FALSE, 'Invalid track. Must be: dsa, ml, systems, dev';
    RETURN;
  END IF;
  
  -- Validate difficulty
  IF p_difficulty NOT IN ('bronze', 'silver', 'gold') THEN
    RETURN QUERY SELECT NULL::INTEGER, FALSE, 'Invalid difficulty. Must be: bronze, silver, gold';
    RETURN;
  END IF;
  
  -- Set order index if not provided
  IF p_order_index IS NULL THEN
    SELECT COALESCE(MAX(order_index), 0) + 1 INTO max_order 
    FROM questions 
    WHERE track = p_track AND difficulty = p_difficulty;
  ELSE
    max_order := p_order_index;
  END IF;
  
  -- Insert question
  INSERT INTO questions (track, difficulty, title, description, answer, points, hints, order_index)
  VALUES (p_track, p_difficulty, p_title, p_description, p_answer, p_points, p_hints, max_order)
  RETURNING id INTO new_question_id;
  
  RETURN QUERY SELECT new_question_id, TRUE, 'Question added successfully';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to submit answer (verification done client-side with bcrypt)
CREATE OR REPLACE FUNCTION submit_answer(
  p_team_id UUID,
  p_question_id INTEGER,
  p_submitted_answer TEXT,
  p_is_correct BOOLEAN
)
RETURNS TABLE(success BOOLEAN, is_correct BOOLEAN, points_earned INTEGER, attempts INTEGER, message TEXT) AS $$
DECLARE
  question_record RECORD;
  progress_record RECORD;
  new_attempts INTEGER;
BEGIN
  -- Get question details
  SELECT q.points, q.is_active INTO question_record
  FROM questions q WHERE q.id = p_question_id;
  
  IF question_record.points IS NULL THEN
    RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Question not found';
    RETURN;
  END IF;
  
  IF question_record.is_active = FALSE THEN
    RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Question is not active';
    RETURN;
  END IF;
  
  -- Get current progress
  SELECT tp.is_solved, tp.attempts INTO progress_record
  FROM team_progress tp 
  WHERE tp.team_id = p_team_id AND tp.question_id = p_question_id;
  
  -- Check if already solved
  IF progress_record.is_solved = TRUE THEN
    RETURN QUERY SELECT FALSE, TRUE, question_record.points, progress_record.attempts, 'Question already solved';
    RETURN;
  END IF;
  
  new_attempts := COALESCE(progress_record.attempts, 0) + 1;
  
  -- Update or insert progress based on client-side verification
  INSERT INTO team_progress (team_id, question_id, is_solved, attempts, points_earned, solved_at, last_attempt_at, submitted_answer)
  VALUES (
    p_team_id, 
    p_question_id, 
    p_is_correct, 
    new_attempts, 
    CASE WHEN p_is_correct THEN question_record.points ELSE 0 END,
    CASE WHEN p_is_correct THEN NOW() ELSE NULL END,
    NOW(),
    p_submitted_answer
  )
  ON CONFLICT (team_id, question_id)
  DO UPDATE SET
    is_solved = p_is_correct,
    attempts = new_attempts,
    points_earned = CASE WHEN p_is_correct THEN question_record.points ELSE team_progress.points_earned END,
    solved_at = CASE WHEN p_is_correct THEN NOW() ELSE team_progress.solved_at END,
    last_attempt_at = NOW(),
    submitted_answer = p_submitted_answer;
  
  -- Update team total score if correct
  IF p_is_correct THEN
    UPDATE teams SET 
      total_score = total_score + question_record.points,
      updated_at = NOW()
    WHERE id = p_team_id;
    
    RETURN QUERY SELECT TRUE, TRUE, question_record.points, new_attempts, 'Correct answer! Points awarded.';
  ELSE
    RETURN QUERY SELECT TRUE, FALSE, 0, new_attempts, 'Incorrect answer. Try again!';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get questions by track and difficulty
CREATE OR REPLACE FUNCTION get_questions_by_track_difficulty(p_track TEXT, p_difficulty TEXT)
RETURNS TABLE(
  id INTEGER,
  title TEXT,
  description TEXT,
  points INTEGER,
  hints TEXT[],
  order_index INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT q.id, q.title, q.description, q.points, q.hints, q.order_index
  FROM questions q
  WHERE q.track = p_track 
    AND q.difficulty = p_difficulty 
    AND q.is_active = TRUE
  ORDER BY q.order_index;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ========================= VIEWS =========================

-- Leaderboard view (updated to include movie points)
CREATE OR REPLACE VIEW leaderboard AS
SELECT 
    t.id,
    t.team_name,
    t.total_score,
    COUNT(CASE WHEN tp.is_solved = TRUE THEN 1 END) as solved_questions,
    COUNT(CASE WHEN tmp.is_solved = TRUE THEN 1 END) as solved_movies,
    MAX(GREATEST(tp.solved_at, tmp.solved_at)) as last_solve_time,
    t.created_at
FROM teams t
LEFT JOIN team_progress tp ON t.id = tp.team_id
LEFT JOIN team_movie_progress tmp ON t.id = tmp.team_id
WHERE t.is_active = TRUE
GROUP BY t.id, t.team_name, t.total_score, t.created_at
ORDER BY t.total_score DESC, last_solve_time ASC NULLS LAST, t.created_at ASC;

-- Team progress summary view
CREATE OR REPLACE VIEW team_progress_summary AS
SELECT 
  t.id as team_id,
  t.team_name,
  t.total_score,
  q.track,
  q.difficulty,
  COUNT(q.id) as total_questions,
  COUNT(CASE WHEN tp.is_solved = TRUE THEN 1 END) as solved_questions,
  SUM(CASE WHEN tp.is_solved = TRUE THEN tp.points_earned ELSE 0 END) as track_points
FROM teams t
CROSS JOIN (SELECT DISTINCT track, difficulty FROM questions WHERE is_active = TRUE) td
LEFT JOIN questions q ON q.track = td.track AND q.difficulty = td.difficulty AND q.is_active = TRUE
LEFT JOIN team_progress tp ON tp.team_id = t.id AND tp.question_id = q.id
WHERE t.is_active = TRUE
GROUP BY t.id, t.team_name, t.total_score, q.track, q.difficulty
ORDER BY t.team_name, 
         CASE q.track 
           WHEN 'dsa' THEN 1 
           WHEN 'ml' THEN 2 
           WHEN 'systems' THEN 3 
           WHEN 'dev' THEN 4 
         END,
         CASE q.difficulty 
           WHEN 'bronze' THEN 1 
           WHEN 'silver' THEN 2 
           WHEN 'gold' THEN 3 
         END;

-- ========================= INDEXES =========================
CREATE INDEX IF NOT EXISTS idx_teams_email ON teams(team_leader_email);
CREATE INDEX IF NOT EXISTS idx_teams_name ON teams(team_name);
CREATE INDEX IF NOT EXISTS idx_teams_score ON teams(total_score DESC);
CREATE INDEX IF NOT EXISTS idx_questions_track_difficulty ON questions(track, difficulty, order_index);
CREATE INDEX IF NOT EXISTS idx_team_progress_team_question ON team_progress(team_id, question_id);
CREATE INDEX IF NOT EXISTS idx_team_progress_solved ON team_progress(is_solved, solved_at);
CREATE INDEX IF NOT EXISTS idx_movies_track ON movies(track);
CREATE INDEX IF NOT EXISTS idx_team_movie_progress_team_movie ON team_movie_progress(team_id, movie_id);
CREATE INDEX IF NOT EXISTS idx_team_movie_progress_solved ON team_movie_progress(is_solved, solved_at);

-- ========================= SAMPLE DATA =========================
-- Sample questions will be added by admin using the add_question function
-- Remember to hash the answers before storing using bcryptjs with 10 salt rounds

-- Sample movies can be added using the add_movie function
-- Example:
-- SELECT add_movie('dsa', 'The Matrix', ARRAY['Virtual reality', 'Red pill blue pill', 'Neo'], 100);
-- SELECT add_movie('ml', 'Ex Machina', ARRAY['Artificial intelligence', 'Turing test', 'Robot consciousness'], 100);
-- SELECT add_movie('systems', 'WarGames', ARRAY['Computer hacking', 'Nuclear war simulation', 'WOPR'], 100);
-- SELECT add_movie('dev', 'The Social Network', ARRAY['Facebook origin', 'Harvard students', 'Mark Zuckerberg'], 100);

-- Set up Row Level Security (optional, for additional security)
-- ALTER TABLE teams ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE team_progress ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE movies ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE team_movie_progress ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS movies (
  id SERIAL PRIMARY KEY,
  track VARCHAR(20) NOT NULL CHECK (track IN ('dsa', 'ml', 'systems', 'dev')),
  movie_name TEXT NOT NULL,
  hints TEXT[], -- Array of hints for the movie
  points INTEGER NOT NULL DEFAULT 100,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(track) -- Only one movie per track
);

CREATE TABLE IF NOT EXISTS team_movie_progress (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  movie_id INTEGER REFERENCES movies(id) ON DELETE CASCADE,
  is_solved BOOLEAN DEFAULT FALSE,
  attempts INTEGER DEFAULT 0,
  points_earned INTEGER DEFAULT 0,
  solved_at TIMESTAMP WITH TIME ZONE,
  last_attempt_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  submitted_answer TEXT,
  UNIQUE(team_id, movie_id)
);


-- Function to add a new movie
CREATE OR REPLACE FUNCTION add_movie(
  p_track TEXT,
  p_movie_name TEXT,
  p_hints TEXT[] DEFAULT NULL,
  p_points INTEGER DEFAULT 100
)
RETURNS TABLE(movie_id INTEGER, success BOOLEAN, message TEXT) AS $$
DECLARE
  new_movie_id INTEGER;
BEGIN
  -- Validate track
  IF p_track NOT IN ('dsa', 'ml', 'systems', 'dev') THEN
    RETURN QUERY SELECT NULL::INTEGER, FALSE, 'Invalid track. Must be: dsa, ml, systems, dev';
    RETURN;
  END IF;
  
  -- Check if movie already exists for this track
  IF EXISTS (SELECT 1 FROM movies WHERE track = p_track AND is_active = TRUE) THEN
    RETURN QUERY SELECT NULL::INTEGER, FALSE, 'Movie already exists for this track';
    RETURN;
  END IF;
  
  -- Insert movie
  INSERT INTO movies (track, movie_name, hints, points)
  VALUES (p_track, p_movie_name, p_hints, p_points)
  RETURNING id INTO new_movie_id;
  
  RETURN QUERY SELECT new_movie_id, TRUE, 'Movie added successfully';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to submit movie answer
CREATE OR REPLACE FUNCTION submit_movie_answer(
  p_team_id UUID,
  p_movie_id INTEGER,
  p_submitted_answer TEXT
)
RETURNS TABLE(success BOOLEAN, is_correct BOOLEAN, points_earned INTEGER, attempts INTEGER, message TEXT) AS $$
DECLARE
  movie_record RECORD;
  progress_record RECORD;
  new_attempts INTEGER;
  is_answer_correct BOOLEAN;
BEGIN
  -- Get movie details
  SELECT m.movie_name, m.points, m.is_active INTO movie_record
  FROM movies m WHERE m.id = p_movie_id;
  
  IF movie_record.points IS NULL THEN
    RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Movie not found';
    RETURN;
  END IF;
  
  IF movie_record.is_active = FALSE THEN
    RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Movie is not active';
    RETURN;
  END IF;
  
  -- Check if answer is correct (case insensitive, trim whitespace)
  is_answer_correct := LOWER(TRIM(p_submitted_answer)) = LOWER(TRIM(movie_record.movie_name));
  
  -- Get current progress
  SELECT tmp.is_solved, tmp.attempts INTO progress_record
  FROM team_movie_progress tmp 
  WHERE tmp.team_id = p_team_id AND tmp.movie_id = p_movie_id;
  
  -- Check if already solved
  IF progress_record.is_solved = TRUE THEN
    RETURN QUERY SELECT FALSE, TRUE, movie_record.points, progress_record.attempts, 'Movie already guessed correctly';
    RETURN;
  END IF;
  
  new_attempts := COALESCE(progress_record.attempts, 0) + 1;
  
  -- Update or insert progress
  INSERT INTO team_movie_progress (team_id, movie_id, is_solved, attempts, points_earned, solved_at, last_attempt_at, submitted_answer)
  VALUES (
    p_team_id, 
    p_movie_id, 
    is_answer_correct, 
    new_attempts, 
    CASE WHEN is_answer_correct THEN movie_record.points ELSE 0 END,
    CASE WHEN is_answer_correct THEN NOW() ELSE NULL END,
    NOW(),
    p_submitted_answer
  )
  ON CONFLICT (team_id, movie_id)
  DO UPDATE SET
    is_solved = is_answer_correct,
    attempts = new_attempts,
    points_earned = CASE WHEN is_answer_correct THEN movie_record.points ELSE team_movie_progress.points_earned END,
    solved_at = CASE WHEN is_answer_correct THEN NOW() ELSE team_movie_progress.solved_at END,
    last_attempt_at = NOW(),
    submitted_answer = p_submitted_answer;
  
  -- Update team total score if correct
  IF is_answer_correct THEN
    UPDATE teams SET 
      total_score = total_score + movie_record.points,
      updated_at = NOW()
    WHERE id = p_team_id;
    
    RETURN QUERY SELECT TRUE, TRUE, movie_record.points, new_attempts, 'Correct! Movie guessed successfully.';
  ELSE
    RETURN QUERY SELECT TRUE, FALSE, 0, new_attempts, 'Incorrect movie guess. Try again!';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get movie by track
CREATE OR REPLACE FUNCTION get_movie_by_track(p_track TEXT)
RETURNS TABLE(
  id INTEGER,
  movie_name TEXT,
  hints TEXT[],
  points INTEGER,
  track TEXT
) AS $$
BEGIN
  RETURN QUERY
  SELECT m.id, m.movie_name, m.hints, m.points, m.track
  FROM movies m
  WHERE m.track = p_track 
    AND m.is_active = TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get all movies
CREATE OR REPLACE FUNCTION get_all_movies()
RETURNS TABLE(
  id INTEGER,
  track TEXT,
  movie_name TEXT,
  hints TEXT[],
  points INTEGER,
  is_active BOOLEAN,
  created_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT m.id, m.track, m.movie_name, m.hints, m.points, m.is_active, m.created_at
  FROM movies m
  ORDER BY m.track, m.created_at;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get team movie progress
CREATE OR REPLACE FUNCTION get_team_movie_progress(p_team_id UUID)
RETURNS TABLE(
  movie_id INTEGER,
  track TEXT,
  is_solved BOOLEAN,
  attempts INTEGER,
  points_earned INTEGER,
  solved_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT m.id, m.track, COALESCE(tmp.is_solved, FALSE), COALESCE(tmp.attempts, 0), 
         COALESCE(tmp.points_earned, 0), tmp.solved_at
  FROM movies m
  LEFT JOIN team_movie_progress tmp ON m.id = tmp.movie_id AND tmp.team_id = p_team_id
  WHERE m.is_active = TRUE
  ORDER BY m.track;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;