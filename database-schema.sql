-- InnerveCTF Database Schema
-- Run this in Supabase SQL Editor (https://supabase.com/dashboard -> SQL Editor)
-- WARNING: This will DELETE all existing data and recreate tables from scratch!

-- Drop existing tables (in reverse order of dependencies)
DROP TABLE IF EXISTS public.leaderboard CASCADE;
DROP TABLE IF EXISTS public.trek_progress CASCADE;
DROP TABLE IF EXISTS public.team_progress CASCADE;
DROP TABLE IF EXISTS public.questions CASCADE;
DROP TABLE IF EXISTS public.leagues CASCADE;
DROP TABLE IF EXISTS public.treks CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- 1. Create users table
CREATE TABLE public.users (
    id BIGSERIAL PRIMARY KEY,
    team_name TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create treks table (Dev, DSA, ML, Systems)
CREATE TABLE public.treks (
    id BIGSERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    icon TEXT,
    display_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Create leagues table (Bronze, Silver, Gold, Platinum)
CREATE TABLE public.leagues (
    id BIGSERIAL PRIMARY KEY,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    unlock_points INTEGER NOT NULL DEFAULT 0,
    display_order INTEGER NOT NULL,
    color TEXT,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(trek_id, name)
);

-- 4. Create questions table
CREATE TABLE public.questions (
    id BIGSERIAL PRIMARY KEY,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    league_id BIGINT REFERENCES public.leagues(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    question_text TEXT NOT NULL,
    answer TEXT NOT NULL,
    points INTEGER NOT NULL DEFAULT 10,
    difficulty TEXT,
    hint TEXT,
    display_order INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Create team_progress table
CREATE TABLE public.team_progress (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE,
    question_id BIGINT REFERENCES public.questions(id) ON DELETE CASCADE,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    attempts INTEGER DEFAULT 0,
    is_solved BOOLEAN DEFAULT FALSE,
    points_earned INTEGER DEFAULT 0,
    solved_at TIMESTAMPTZ,
    last_attempt_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(team_id, question_id)
);

-- 6. Create trek_progress table (tracks points per trek for each team)
CREATE TABLE public.trek_progress (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    total_points INTEGER DEFAULT 0,
    questions_solved INTEGER DEFAULT 0,
    current_league_id BIGINT REFERENCES public.leagues(id),
    last_updated TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(team_id, trek_id)
);

-- 7. Create leaderboard table
CREATE TABLE public.leaderboard (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE UNIQUE,
    total_score INTEGER DEFAULT 0,
    questions_solved INTEGER DEFAULT 0,
    last_updated TIMESTAMPTZ DEFAULT NOW()
);

-- 8. Create RPC function to update team scores
CREATE OR REPLACE FUNCTION update_team_score(p_team_id BIGINT, p_trek_id BIGINT, p_points INTEGER)
RETURNS VOID AS $$
DECLARE
    v_new_total INTEGER;
    v_new_league_id BIGINT;
BEGIN
    -- Update trek-specific progress
    INSERT INTO public.trek_progress (team_id, trek_id, total_points, questions_solved, last_updated)
    VALUES (p_team_id, p_trek_id, p_points, 1, NOW())
    ON CONFLICT (team_id, trek_id) 
    DO UPDATE SET 
        total_points = trek_progress.total_points + p_points,
        questions_solved = trek_progress.questions_solved + 1,
        last_updated = NOW()
    RETURNING total_points INTO v_new_total;
    
    -- Determine current league based on points
    SELECT id INTO v_new_league_id
    FROM public.leagues
    WHERE trek_id = p_trek_id AND unlock_points <= v_new_total
    ORDER BY unlock_points DESC
    LIMIT 1;
    
    -- Update current league
    UPDATE public.trek_progress
    SET current_league_id = v_new_league_id
    WHERE team_id = p_team_id AND trek_id = p_trek_id;
    
    -- Update overall leaderboard
    INSERT INTO public.leaderboard (team_id, total_score, questions_solved, last_updated)
    VALUES (p_team_id, p_points, 1, NOW())
    ON CONFLICT (team_id) 
    DO UPDATE SET 
        total_score = leaderboard.total_score + p_points,
        questions_solved = leaderboard.questions_solved + 1,
        last_updated = NOW();
END;
$$ LANGUAGE plpgsql;

-- 9. Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_questions_trek ON public.questions(trek_id);
CREATE INDEX IF NOT EXISTS idx_questions_league ON public.questions(league_id);
CREATE INDEX IF NOT EXISTS idx_leagues_trek ON public.leagues(trek_id);
CREATE INDEX IF NOT EXISTS idx_progress_team ON public.team_progress(team_id);
CREATE INDEX IF NOT EXISTS idx_progress_question ON public.team_progress(question_id);
CREATE INDEX IF NOT EXISTS idx_trek_progress_team ON public.trek_progress(team_id);
CREATE INDEX IF NOT EXISTS idx_trek_progress_trek ON public.trek_progress(trek_id);
CREATE INDEX IF NOT EXISTS idx_leaderboard_score ON public.leaderboard(total_score DESC);

-- 10. Enable Row Level Security (RLS)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leagues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trek_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leaderboard ENABLE ROW LEVEL SECURITY;

-- 11. Create RLS Policies (allow all for now - adjust based on your needs)
CREATE POLICY "Enable read access for all users" ON public.users FOR SELECT USING (true);
CREATE POLICY "Enable insert for all users" ON public.users FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable read access for all treks" ON public.treks FOR SELECT USING (true);

CREATE POLICY "Enable read access for all leagues" ON public.leagues FOR SELECT USING (true);

CREATE POLICY "Enable read access for all questions" ON public.questions FOR SELECT USING (true);

CREATE POLICY "Enable all access for team_progress" ON public.team_progress FOR ALL USING (true);

CREATE POLICY "Enable all access for trek_progress" ON public.trek_progress FOR ALL USING (true);

CREATE POLICY "Enable read access for leaderboard" ON public.leaderboard FOR SELECT USING (true);
CREATE POLICY "Enable insert/update for leaderboard" ON public.leaderboard FOR ALL USING (true);

-- 12. Insert Treks
INSERT INTO public.treks (name, description, icon, display_order) VALUES
('Dev', 'Web Development & Programming Challenges', '💻', 1),
('DSA', 'Data Structures & Algorithms', '🧮', 2),
('ML', 'Machine Learning & AI', '🤖', 3),
('Systems', 'Operating Systems & Computer Architecture', '⚙️', 4);

-- 13. Insert Leagues for Each Trek
-- Dev Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Bronze', 0, 1, '#CD7F32', 'Beginner level challenges'),
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Silver', 500, 2, '#C0C0C0', 'Intermediate challenges'),
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Gold', 1500, 3, '#FFD700', 'Advanced challenges'),
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Platinum', 3000, 4, '#E5E4E2', 'Expert level challenges');

-- DSA Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Bronze', 0, 1, '#CD7F32', 'Basic data structures'),
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Silver', 500, 2, '#C0C0C0', 'Intermediate algorithms'),
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Gold', 1500, 3, '#FFD700', 'Advanced problems'),
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Platinum', 3000, 4, '#E5E4E2', 'Competitive level');

-- ML Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 'Bronze', 0, 1, '#CD7F32', 'ML fundamentals'),
((SELECT id FROM public.treks WHERE name = 'ML'), 'Silver', 500, 2, '#C0C0C0', 'Model building'),
((SELECT id FROM public.treks WHERE name = 'ML'), 'Gold', 1500, 3, '#FFD700', 'Advanced ML'),
((SELECT id FROM public.treks WHERE name = 'ML'), 'Platinum', 3000, 4, '#E5E4E2', 'Deep learning & research');

-- Systems Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Bronze', 0, 1, '#CD7F32', 'Basic OS concepts'),
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Silver', 500, 2, '#C0C0C0', 'System internals'),
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Gold', 1500, 3, '#FFD700', 'Advanced systems'),
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Platinum', 3000, 4, '#E5E4E2', 'System design & architecture');
-- ============================================================================
-- 14. Insert Sample Questions
-- ============================================================================

-- DEV TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'HTML Basics', 'What does HTML stand for?', 'What is the full form of HTML?', 'HyperText Markup Language', 50, 'easy', 'It''s the foundation of web pages', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'CSS Color Code', 'Identify the color', 'What color is #FF0000 in CSS?', 'red', 75, 'easy', 'It''s a primary color', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'JavaScript Variable', 'Variable declaration', 'Which keyword is used to declare a constant in JavaScript?', 'const', 100, 'easy', 'It cannot be reassigned', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'HTTP Status', 'Success status code', 'What HTTP status code indicates success?', '200', 125, 'easy', 'Everything is OK', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Git Command', 'Version control basics', 'What git command is used to save changes?', 'commit', 150, 'easy', 'You do this before pushing', 5);

-- DEV TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'React Hook', 'State management', 'What React hook is used for side effects?', 'useEffect', 200, 'medium', 'It runs after render', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'REST API', 'HTTP methods', 'Which HTTP method is used to update a resource?', 'PUT', 225, 'medium', 'Not POST or GET', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Database Query', 'SQL basics', 'What SQL keyword retrieves data from a database?', 'SELECT', 250, 'medium', 'You need to choose specific data', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Authentication', 'Web security', 'What does JWT stand for?', 'JSON Web Token', 275, 'medium', 'It''s used for authentication', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Package Manager', 'Node.js ecosystem', 'What command installs all dependencies from package.json?', 'npm install', 300, 'medium', 'Most common npm command', 5);

-- DEV TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'Async Programming', 'JavaScript promises', 'What keyword is used to wait for a promise in async functions?', 'await', 400, 'hard', 'Used with async', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'WebSocket', 'Real-time communication', 'What port does WebSocket typically use for secure connections?', '443', 450, 'hard', 'Same as HTTPS', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'Docker Container', 'Containerization', 'What file defines a Docker image?', 'Dockerfile', 500, 'hard', 'No extension needed', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'GraphQL', 'API query language', 'In GraphQL, what is used to modify data?', 'mutation', 550, 'hard', 'Not query', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'CI/CD Pipeline', 'DevOps', 'What does CI stand for in CI/CD?', 'Continuous Integration', 600, 'hard', 'Automated testing and merging', 5);

-- DEV TREK - Platinum League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Platinum'),
 'Microservices', 'Architecture pattern', 'What pattern is used for service discovery in microservices?', 'Service Registry', 750, 'expert', 'Like a phone book for services', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Platinum'),
 'OAuth 2.0', 'Advanced auth', 'What grant type is most secure for web apps?', 'Authorization Code', 800, 'expert', 'Uses a code exchange', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Platinum'),
 'Server-Side Rendering', 'Performance optimization', 'What Next.js function is used for SSR?', 'getServerSideProps', 850, 'expert', 'Runs on every request', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Platinum'),
 'WebAssembly', 'Low-level web', 'What is the file extension for WebAssembly binaries?', 'wasm', 900, 'expert', 'Four letters', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Platinum'),
 'Kubernetes', 'Container orchestration', 'What is the smallest deployable unit in Kubernetes?', 'Pod', 1000, 'expert', 'Can contain multiple containers', 5);

-- ============================================================================
-- DSA TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Bronze'),
 'Array Basics', 'Data structure fundamentals', 'What is the time complexity of accessing an array element by index?', 'O(1)', 50, 'easy', 'It''s constant time', 1),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Bronze'),
 'Stack Operation', 'LIFO structure', 'What operation removes an element from a stack?', 'pop', 75, 'easy', 'Opposite of push', 2),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Bronze'),
 'Queue Principle', 'FIFO structure', 'What does FIFO stand for?', 'First In First Out', 100, 'easy', 'Like a line at a store', 3),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Bronze'),
 'Linked List', 'Node-based structure', 'What does each node in a linked list contain?', 'data and pointer', 125, 'easy', 'Two main components', 4),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Bronze'),
 'Binary Search', 'Search algorithm', 'What type of array does binary search require?', 'sorted', 150, 'easy', 'Elements must be in order', 5);

-- DSA TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Silver'),
 'Tree Traversal', 'Binary tree', 'What traversal visits root before children?', 'preorder', 200, 'medium', 'Root is first', 1),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Silver'),
 'Hash Table', 'Hash-based structure', 'What is the average time complexity of hash table lookup?', 'O(1)', 225, 'medium', 'Very fast average case', 2),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Silver'),
 'Sorting Algorithm', 'Efficient sorting', 'What sorting algorithm has O(n log n) time complexity?', 'mergesort', 250, 'medium', 'Divide and conquer', 3),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Silver'),
 'Graph Representation', 'Graph data structure', 'What are the two main ways to represent a graph?', 'adjacency matrix and adjacency list', 275, 'medium', 'Matrix or list', 4),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Silver'),
 'Heap Property', 'Binary heap', 'In a max heap, what relationship exists between parent and child?', 'parent greater than children', 300, 'medium', 'Max means maximum at top', 5);

-- DSA TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Gold'),
 'Dynamic Programming', 'Optimization technique', 'What principle allows DP to work efficiently?', 'optimal substructure', 400, 'hard', 'Breaking into smaller problems', 1),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Gold'),
 'Graph Algorithm', 'Shortest path', 'What algorithm finds shortest path in weighted graphs?', 'Dijkstra', 450, 'hard', 'Named after Dutch computer scientist', 2),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Gold'),
 'Trie Data Structure', 'String search', 'What is another name for a Trie?', 'prefix tree', 500, 'hard', 'Used for string prefixes', 3),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Gold'),
 'Balanced Tree', 'Self-balancing BST', 'What tree structure guarantees O(log n) operations?', 'AVL tree', 550, 'hard', 'Named after two inventors', 4),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Gold'),
 'Backtracking', 'Recursive technique', 'What problem is commonly solved with backtracking?', 'N-Queens', 600, 'hard', 'Chess board puzzle', 5);

-- DSA TREK - Platinum League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Platinum'),
 'Advanced Graph', 'Network flow', 'What algorithm solves maximum flow problem?', 'Ford-Fulkerson', 750, 'expert', 'Used in network optimization', 1),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Platinum'),
 'String Algorithm', 'Pattern matching', 'What is the time complexity of KMP algorithm?', 'O(n+m)', 800, 'expert', 'Linear time pattern matching', 2),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Platinum'),
 'Segment Tree', 'Range query', 'What is the height of a segment tree for n elements?', 'log n', 850, 'expert', 'Tree height is logarithmic', 3),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Platinum'),
 'Suffix Array', 'String processing', 'What structure can be built from suffix array in O(n)?', 'LCP array', 900, 'expert', 'Longest Common Prefix', 4),

((SELECT id FROM public.treks WHERE name = 'DSA'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'DSA') AND name = 'Platinum'),
 'Complexity Theory', 'NP-Complete', 'What problem class is travelling salesman?', 'NP-Complete', 1000, 'expert', 'Hard to solve, easy to verify', 5);

-- ============================================================================
-- ML TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'ML Basics', 'Supervised learning', 'What type of ML uses labeled data?', 'supervised', 50, 'easy', 'Teacher provides answers', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'Linear Regression', 'Prediction algorithm', 'What does linear regression predict?', 'continuous values', 75, 'easy', 'Numbers, not categories', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'Classification', 'Categorical prediction', 'What algorithm is used for binary classification?', 'logistic regression', 100, 'easy', 'Despite name, used for classification', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'Training Data', 'Dataset splitting', 'What percentage is typically used for training data?', '80', 125, 'easy', 'Most common split is 80-20', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'Overfitting', 'Model problem', 'What happens when a model learns training data too well?', 'overfitting', 150, 'easy', 'Too specific to training data', 5);

-- ML TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'Neural Network', 'Deep learning basics', 'What activation function is most common in hidden layers?', 'ReLU', 200, 'medium', 'Rectified Linear Unit', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'Gradient Descent', 'Optimization', 'What does gradient descent minimize?', 'loss function', 225, 'medium', 'Error or cost', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'Decision Tree', 'Tree-based model', 'What metric measures node impurity?', 'Gini', 250, 'medium', 'Gini index or entropy', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'Clustering', 'Unsupervised learning', 'What algorithm is used for clustering?', 'K-Means', 275, 'medium', 'K number of clusters', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'Regularization', 'Prevent overfitting', 'What are the two main types of regularization?', 'L1 and L2', 300, 'medium', 'Lasso and Ridge', 5);

-- ML TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'CNN Architecture', 'Computer vision', 'What layer reduces spatial dimensions in CNN?', 'pooling', 400, 'hard', 'Max pooling or average pooling', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'RNN Problem', 'Sequential data', 'What problem do LSTMs solve in RNNs?', 'vanishing gradient', 450, 'hard', 'Gradient disappears over time', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'Ensemble Learning', 'Combining models', 'What technique combines multiple weak learners?', 'boosting', 500, 'hard', 'AdaBoost, XGBoost', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'Attention Mechanism', 'Transformer architecture', 'What mechanism allows models to focus on relevant parts?', 'attention', 550, 'hard', 'Key component of transformers', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'Transfer Learning', 'Pre-trained models', 'What large model is used for NLP tasks?', 'BERT', 600, 'hard', 'Bidirectional Encoder Representations', 5);

-- ML TREK - Platinum League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Platinum'),
 'GAN Architecture', 'Generative models', 'What are the two networks in a GAN?', 'generator and discriminator', 750, 'expert', 'One creates, one judges', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Platinum'),
 'Reinforcement Learning', 'RL fundamentals', 'What is the reward signal called in RL?', 'return', 800, 'expert', 'Cumulative reward', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Platinum'),
 'AutoML', 'Automated machine learning', 'What process searches for best hyperparameters?', 'hyperparameter tuning', 850, 'expert', 'Grid search or random search', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Platinum'),
 'Vision Transformer', 'Modern architecture', 'What does ViT divide images into?', 'patches', 900, 'expert', 'Image patches as tokens', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Platinum'),
 'Large Language Model', 'State of the art', 'What architecture is GPT based on?', 'transformer', 1000, 'expert', 'Attention is all you need', 5);

-- ============================================================================
-- SYSTEMS TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'OS Basics', 'Operating system fundamentals', 'What is the core of an operating system called?', 'kernel', 50, 'easy', 'The central component', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Process vs Thread', 'Execution units', 'What is lighter than a process?', 'thread', 75, 'easy', 'Shares memory space', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Memory Hierarchy', 'Storage levels', 'What is the fastest type of memory?', 'cache', 100, 'easy', 'Closer to CPU than RAM', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'File System', 'Storage organization', 'What structure organizes files hierarchically?', 'directory tree', 125, 'easy', 'Folders within folders', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'CPU Scheduling', 'Process management', 'What algorithm gives each process equal CPU time?', 'Round Robin', 150, 'easy', 'Takes turns', 5);

-- SYSTEMS TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Virtual Memory', 'Memory management', 'What technique allows using disk as RAM?', 'paging', 200, 'medium', 'Swapping pages', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Deadlock', 'Concurrency problem', 'How many conditions must hold for deadlock?', '4', 225, 'medium', 'Coffman conditions', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Interrupt Handling', 'Hardware signals', 'What mechanism handles asynchronous events?', 'interrupt', 250, 'medium', 'Hardware or software signal', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'IPC', 'Inter-process communication', 'What mechanism allows processes to share data?', 'shared memory', 275, 'medium', 'Common memory region', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Disk Scheduling', 'I/O optimization', 'What algorithm moves disk head like an elevator?', 'SCAN', 300, 'medium', 'Goes up and down', 5);

-- SYSTEMS TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Page Replacement', 'Virtual memory algorithm', 'What algorithm replaces the least recently used page?', 'LRU', 400, 'hard', 'Least Recently Used', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Synchronization', 'Concurrent access', 'What primitive provides mutual exclusion?', 'mutex', 450, 'hard', 'Mutual exclusion lock', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'File System Implementation', 'Storage structure', 'What structure tracks free disk blocks?', 'bitmap', 500, 'hard', 'Array of bits', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Memory Segmentation', 'Memory division', 'What table maps logical to physical addresses?', 'segment table', 550, 'hard', 'Maps segments', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Context Switch', 'Process switching', 'What is saved during context switch?', 'PCB', 600, 'hard', 'Process Control Block', 5);

-- SYSTEMS TREK - Platinum League Questions
INSERT INTO public.questions (trek_id, league_id, title, description, question_text, answer, points, difficulty, hint, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Platinum'),
 'RAID Configuration', 'Redundant storage', 'What RAID level provides disk mirroring?', 'RAID 1', 750, 'expert', 'Exact copy on another disk', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Platinum'),
 'Cache Coherence', 'Multiprocessor systems', 'What protocol maintains cache consistency?', 'MESI', 800, 'expert', 'Modified, Exclusive, Shared, Invalid', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Platinum'),
 'Linux Kernel', 'System internals', 'What system call creates a new process?', 'fork', 850, 'expert', 'Creates child process', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Platinum'),
 'Memory Mapped I/O', 'I/O techniques', 'What technique maps files to memory addresses?', 'mmap', 900, 'expert', 'Maps files into virtual memory', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Platinum'),
 'Distributed Systems', 'Consistency models', 'What consensus algorithm tolerates Byzantine faults?', 'PBFT', 1000, 'expert', 'Practical Byzantine Fault Tolerance', 5);