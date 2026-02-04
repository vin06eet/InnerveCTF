-- SQL Query to create test users for CTF authentication
-- Copy and paste this into your Supabase SQL Editor

-- Create users table if it doesn't exist
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    team_name VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    last_login TIMESTAMP
);

-- Insert test users for development/testing
INSERT INTO users (email, team_name, password) VALUES
('team1@ctf.com', 'Detective Squad Alpha', 'password123'),
('team2@ctf.com', 'Mystery Hunters Beta', 'password456'),
('team3@ctf.com', 'Crime Solvers Gamma', 'password789'),
('sherlock@ctf.com', 'Holmes Investigation', 'elementary'),
('watson@ctf.com', 'Watson Medical Team', 'doctor123'),
('admin@ctf.com', 'Admin Team', 'admin123')
ON CONFLICT (email) DO NOTHING;

-- Verify the users were created successfully
SELECT id, email, team_name, created_at FROM users ORDER BY id;