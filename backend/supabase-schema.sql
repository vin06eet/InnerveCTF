-- ========================= USERS TABLE (Teams) =========================
CREATE TABLE IF NOT EXISTS users (
  id BIGSERIAL PRIMARY KEY,
  team_name VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT TRUE,
  total_score INTEGER DEFAULT 0,
  last_login TIMESTAMP WITH TIME ZONE
);

-- ========================= TREKS TABLE =========================
CREATE TABLE IF NOT EXISTS treks (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL,
  display_name VARCHAR(100) NOT NULL,
  description TEXT,
  display_order INTEGER DEFAULT 1,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================= LEAGUES TABLE (Difficulty Levels) =========================
CREATE TABLE IF NOT EXISTS leagues (
  id BIGSERIAL PRIMARY KEY,
  trek_id BIGINT NOT NULL REFERENCES treks(id) ON DELETE CASCADE,
  name VARCHAR(50) NOT NULL, -- bronze, silver, gold
  display_name VARCHAR(100) NOT NULL,
  unlock_points INTEGER NOT NULL DEFAULT 0,
  display_order INTEGER DEFAULT 1,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(trek_id, name),
  UNIQUE(trek_id, display_order)
);

-- ========================= QUESTIONS TABLE =========================
CREATE TABLE IF NOT EXISTS questions (
  id BIGSERIAL PRIMARY KEY,
  trek_id BIGINT NOT NULL REFERENCES treks(id) ON DELETE CASCADE,
  league_id BIGINT NOT NULL REFERENCES leagues(id) ON DELETE CASCADE,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  answer TEXT NOT NULL, -- Store the correct answer as bcrypt hash (use hashAllFlags utility)
  points INTEGER NOT NULL DEFAULT 0,
  hints TEXT[], -- Array of hints
  display_order INTEGER DEFAULT 1,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(trek_id, league_id, display_order)
);

-- ========================= TEAM PROGRESS TABLE =========================
CREATE TABLE IF NOT EXISTS team_progress (
  id BIGSERIAL PRIMARY KEY,
  team_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  question_id BIGINT REFERENCES questions(id) ON DELETE CASCADE,
  is_solved BOOLEAN DEFAULT FALSE,
  attempts INTEGER DEFAULT 0,
  points_earned INTEGER DEFAULT 0,
  solved_at TIMESTAMP WITH TIME ZONE,
  last_attempt_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  submitted_answer TEXT, -- Store last submitted answer
  UNIQUE(team_id, question_id)
);

-- ========================= TREK PROGRESS TABLE =========================
CREATE TABLE IF NOT EXISTS trek_progress (
  id BIGSERIAL PRIMARY KEY,
  team_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  trek_id BIGINT REFERENCES treks(id) ON DELETE CASCADE,
  total_points INTEGER DEFAULT 0,
  questions_solved INTEGER DEFAULT 0,
  current_league_id BIGINT REFERENCES leagues(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(team_id, trek_id)
);

-- ========================= TREK MOVIES TABLE =========================
CREATE TABLE IF NOT EXISTS trek_movies (
  id BIGSERIAL PRIMARY KEY,
  team_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  trek_id BIGINT NOT NULL REFERENCES treks(id) ON DELETE CASCADE,
  movie_name TEXT NOT NULL,
  movie_number INTEGER NOT NULL,
  image_number INTEGER NOT NULL,
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(team_id, trek_id)
);

-- ========================= LEADERBOARD TABLE =========================
CREATE TABLE IF NOT EXISTS leaderboard (
  id BIGSERIAL PRIMARY KEY,
  team_id BIGINT UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  total_score INTEGER DEFAULT 0,
  questions_solved INTEGER DEFAULT 0,
  last_submission_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================= FUNCTIONS =========================

-- Enable pgcrypto extension for password hashing
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Function to register new user (team)
CREATE OR REPLACE FUNCTION register_user(
  p_team_name TEXT, 
  p_email TEXT, 
  p_password TEXT
)
RETURNS TABLE(user_id BIGINT, success BOOLEAN, message TEXT) AS $$
DECLARE
  new_user_id BIGINT;
  password_hash TEXT;
BEGIN
  -- Validation
  IF LENGTH(p_team_name) < 3 OR LENGTH(p_team_name) > 50 THEN
    RETURN QUERY SELECT NULL::BIGINT, FALSE, 'Team name must be between 3 and 50 characters';
    RETURN;
  END IF;
  
  IF LENGTH(p_password) < 6 THEN
    RETURN QUERY SELECT NULL::BIGINT, FALSE, 'Password must be at least 6 characters';
    RETURN;
  END IF;
  
  -- Check if team name already exists
  IF EXISTS (SELECT 1 FROM users WHERE LOWER(team_name) = LOWER(p_team_name)) THEN
    RETURN QUERY SELECT NULL::BIGINT, FALSE, 'Team name already exists';
    RETURN;
  END IF;
  
  -- Check if email already exists
  IF EXISTS (SELECT 1 FROM users WHERE LOWER(email) = LOWER(p_email)) THEN
    RETURN QUERY SELECT NULL::BIGINT, FALSE, 'Email already registered';
    RETURN;
  END IF;
  
  -- Generate password hash
  password_hash := crypt(p_password, gen_salt('bf', 10));
  
  -- Insert new user
  INSERT INTO users (team_name, email, password_hash)
  VALUES (p_team_name, p_email, password_hash)
  RETURNING id INTO new_user_id;
  
  -- Initialize leaderboard entry
  INSERT INTO leaderboard (team_id, total_score, questions_solved)
  VALUES (new_user_id, 0, 0);
  
  RETURN QUERY SELECT new_user_id, TRUE, 'Team registered successfully';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to authenticate user
CREATE OR REPLACE FUNCTION authenticate_user(p_email TEXT, p_password TEXT)
RETURNS TABLE(user_id BIGINT, team_name TEXT, success BOOLEAN, message TEXT) AS $$
DECLARE
  user_record RECORD;
BEGIN
  -- Get user record
  SELECT u.id, u.team_name, u.password_hash, u.is_active INTO user_record
  FROM users u 
  WHERE LOWER(u.email) = LOWER(p_email);
  
  -- Check if user exists
  IF user_record.id IS NULL THEN
    RETURN QUERY SELECT NULL::BIGINT, NULL::TEXT, FALSE, 'Invalid email or password';
    RETURN;
  END IF;
  
  -- Check if user is active
  IF user_record.is_active = FALSE THEN
    RETURN QUERY SELECT NULL::BIGINT, NULL::TEXT, FALSE, 'Account is disabled';
    RETURN;
  END IF;
  
  -- Verify password
  IF user_record.password_hash = crypt(p_password, user_record.password_hash) THEN
    -- Update last login
    UPDATE users SET last_login = NOW() WHERE id = user_record.id;
    
    RETURN QUERY SELECT user_record.id, user_record.team_name, TRUE, 'Login successful';
  ELSE
    RETURN QUERY SELECT NULL::BIGINT, NULL::TEXT, FALSE, 'Invalid email or password';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- Function to submit answer (verification done client-side with bcrypt)
CREATE OR REPLACE FUNCTION submit_answer(
  p_team_id BIGINT,
  p_question_id BIGINT,
  p_submitted_answer TEXT,
  p_is_correct BOOLEAN
)
RETURNS TABLE(success BOOLEAN, is_correct BOOLEAN, points_earned INTEGER, attempts INTEGER, message TEXT) AS $$
DECLARE
  question_record RECORD;
  progress_record RECORD;
  trek_record RECORD;
  new_attempts INTEGER;
BEGIN
  -- Get question details
  SELECT q.points, q.is_active, q.trek_id, q.league_id INTO question_record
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
  
  -- If correct, update trek progress and leaderboard
  IF p_is_correct THEN
    -- Update or insert trek progress
    INSERT INTO trek_progress (team_id, trek_id, total_points, questions_solved)
    VALUES (
      p_team_id,
      question_record.trek_id,
      question_record.points,
      1
    )
    ON CONFLICT (team_id, trek_id)
    DO UPDATE SET
      total_points = trek_progress.total_points + question_record.points,
      questions_solved = trek_progress.questions_solved + 1,
      updated_at = NOW();
    
    -- Update user total score
    UPDATE users SET 
      total_score = total_score + question_record.points,
      updated_at = NOW()
    WHERE id = p_team_id;
    
    -- Update leaderboard
    INSERT INTO leaderboard (team_id, total_score, questions_solved, last_submission_at)
    VALUES (
      p_team_id,
      question_record.points,
      1,
      NOW()
    )
    ON CONFLICT (team_id)
    DO UPDATE SET
      total_score = leaderboard.total_score + question_record.points,
      questions_solved = leaderboard.questions_solved + 1,
      last_submission_at = NOW(),
      updated_at = NOW();
    
    RETURN QUERY SELECT TRUE, TRUE, question_record.points, new_attempts, 'Correct answer! Points awarded.';
  ELSE
    RETURN QUERY SELECT TRUE, FALSE, 0, new_attempts, 'Incorrect answer. Try again!';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to update team score (for compatibility)
CREATE OR REPLACE FUNCTION update_team_score(
  p_team_id BIGINT,
  p_points INTEGER
)
RETURNS BOOLEAN AS $$
BEGIN
  -- Update user total score
  UPDATE users SET 
    total_score = total_score + p_points,
    updated_at = NOW()
  WHERE id = p_team_id;
  
  -- Update leaderboard
  UPDATE leaderboard SET
    total_score = total_score + p_points,
    updated_at = NOW()
  WHERE team_id = p_team_id;
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ========================= VIEWS =========================

-- Updated leaderboard view
CREATE OR REPLACE VIEW leaderboard_view AS
SELECT 
  l.id,
  u.team_name,
  l.total_score,
  l.questions_solved,
  l.last_submission_at,
  u.created_at
FROM leaderboard l
JOIN users u ON l.team_id = u.id
WHERE u.is_active = TRUE
ORDER BY l.total_score DESC, l.last_submission_at ASC NULLS LAST, u.created_at ASC;

-- ========================= INDEXES =========================
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_team_name ON users(team_name);
CREATE INDEX IF NOT EXISTS idx_users_total_score ON users(total_score DESC);
CREATE INDEX IF NOT EXISTS idx_questions_trek ON questions(trek_id, league_id, display_order);
CREATE INDEX IF NOT EXISTS idx_questions_active ON questions(is_active);
CREATE INDEX IF NOT EXISTS idx_leagues_trek ON leagues(trek_id, display_order);
CREATE INDEX IF NOT EXISTS idx_team_progress_team ON team_progress(team_id, question_id);
CREATE INDEX IF NOT EXISTS idx_team_progress_solved ON team_progress(is_solved, solved_at);
CREATE INDEX IF NOT EXISTS idx_trek_progress_team ON trek_progress(team_id, trek_id);
CREATE INDEX IF NOT EXISTS idx_trek_progress_trek ON trek_progress(trek_id);
CREATE INDEX IF NOT EXISTS idx_trek_movies_team_id ON trek_movies(team_id);
CREATE INDEX IF NOT EXISTS idx_trek_movies_trek_id ON trek_movies(trek_id);
CREATE INDEX IF NOT EXISTS idx_leaderboard_team ON leaderboard(team_id);
CREATE INDEX IF NOT EXISTS idx_leaderboard_score ON leaderboard(total_score DESC);

-- ========================= SAMPLE DATA =========================
-- Insert sample treks
INSERT INTO treks (name, display_name, description, display_order) VALUES
('dev', 'Development', 'Web and software development challenges', 1),
('dsa', 'DSA', 'Data structures and algorithms challenges', 2),
('ml', 'ML', 'Machine learning and AI challenges', 3),
('systems', 'Systems', 'System design and architecture challenges', 4)
ON CONFLICT (name) DO NOTHING;

-- Insert sample leagues for each trek
INSERT INTO leagues (trek_id, name, display_name, unlock_points, display_order) 
SELECT t.id, 'bronze', 'Bronze League', 0, 1 FROM treks t
UNION ALL
SELECT t.id, 'silver', 'Silver League', 1000, 2 FROM treks t
UNION ALL
SELECT t.id, 'gold', 'Gold League', 2500, 3 FROM treks t
ON CONFLICT (trek_id, name) DO NOTHING;

-- Set up Row Level Security (optional, for additional security)
-- ALTER TABLE users ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE team_progress ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE trek_progress ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE trek_movies ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE leaderboard ENABLE ROW LEVEL SECURITY;
  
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