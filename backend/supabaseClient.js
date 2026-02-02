import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

const supabase = createClient(supabaseUrl, supabaseKey, {
  auth: {
    persistSession: true,
    storageKey: 'innervectf-auth'
  }
});

// ========================= TEAM AUTHENTICATION =========================

/**
 * Register a new team
 * @param {string} teamName - Unique team name
 * @param {string} teamLeaderEmail - Team leader's email
 * @param {string} password - Team password
 */
export async function registerTeam(teamName, teamLeaderEmail, password) {
  try {
    const { data, error } = await supabase.rpc('register_team', {
      p_team_name: teamName,
      p_team_leader_email: teamLeaderEmail,
      p_password: password
    });

    if (error) {
      console.error('Team registration error:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    if (!result.success) {
      return { success: false, error: result.message };
    }

    // Get the created team data
    const { data: teamData, error: teamError } = await supabase
      .from('teams')
      .select('id, team_name, team_leader_email, total_score, created_at')
      .eq('id', result.team_id)
      .single();

    if (teamError) {
      return { success: false, error: 'Registration successful but failed to fetch team data' };
    }

    return { success: true, team: teamData };
  } catch (error) {
    console.error('Team registration error:', error);
    return { success: false, error: 'Registration failed. Please try again.' };
  }
}

/**
 * Login team
 * @param {string} teamLeaderEmail - Team leader's email
 * @param {string} password - Team password
 */
export async function loginTeam(teamLeaderEmail, password) {
  try {
    const { data, error } = await supabase.rpc('authenticate_team', {
      p_email: teamLeaderEmail,
      p_password: password
    });

    if (error) {
      console.error('Team login error:', error);
      return { success: false, error: 'Login failed. Please try again.' };
    }

    const result = data[0];
    if (!result.success) {
      return { success: false, error: result.message };
    }

    // Get full team data
    const { data: teamData, error: teamError } = await supabase
      .from('teams')
      .select('id, team_name, team_leader_email, total_score, created_at, last_login')
      .eq('id', result.team_id)
      .single();

    if (teamError) {
      return { success: false, error: 'Login successful but failed to fetch team data' };
    }

    return { success: true, team: teamData };
  } catch (error) {
    console.error('Team login error:', error);
    return { success: false, error: 'Login failed. Please try again.' };
  }
}

/**
 * Get team by ID
 * @param {string} teamId - Team ID
 */
export async function getTeamById(teamId) {
  try {
    const { data, error } = await supabase
      .from('teams')
      .select('id, team_name, team_leader_email, total_score, created_at, last_login')
      .eq('id', teamId)
      .eq('is_active', true)
      .single();

    if (error) {
      return { success: false, error: 'Team not found' };
    }

    return { success: true, team: data };
  } catch (error) {
    return { success: false, error: 'Failed to fetch team data' };
  }
}

// ========================= QUESTIONS MANAGEMENT =========================

/**
 * Get questions by track and difficulty
 * @param {string} track - Track: 'dsa', 'ml', 'systems', 'dev'
 * @param {string} difficulty - Difficulty: 'bronze', 'silver', 'gold'
 */
export async function getQuestionsByTrackDifficulty(track, difficulty) {
  try {
    const { data, error } = await supabase.rpc('get_questions_by_track_difficulty', {
      p_track: track,
      p_difficulty: difficulty
    });

    if (error) {
      console.error('Error fetching questions:', error);
      return { success: false, error: 'Failed to fetch questions' };
    }

    return { success: true, questions: data };
  } catch (error) {
    console.error('Error getting questions:', error);
    return { success: false, error: 'Failed to fetch questions' };
  }
}

/**
 * Get all tracks and difficulties with question counts
 */
export async function getTracksOverview() {
  try {
    const { data, error } = await supabase
      .from('questions')
      .select('track, difficulty')
      .eq('is_active', true);

    if (error) {
      console.error('Error fetching tracks overview:', error);
      return { success: false, error: 'Failed to fetch tracks' };
    }

    // Group by track and difficulty
    const overview = {};
    data.forEach(({ track, difficulty }) => {
      if (!overview[track]) {
        overview[track] = {};
      }
      if (!overview[track][difficulty]) {
        overview[track][difficulty] = 0;
      }
      overview[track][difficulty]++;
    });

    return { success: true, overview };
  } catch (error) {
    return { success: false, error: 'Failed to fetch tracks overview' };
  }
}

/**
 * Get single question by ID (for displaying question details)
 * @param {number} questionId - Question ID
 */
export async function getQuestionById(questionId) {
  try {
    const { data, error } = await supabase
      .from('questions')
      .select('id, track, difficulty, title, description, points, hints, order_index')
      .eq('id', questionId)
      .eq('is_active', true)
      .single();

    if (error) {
      return { success: false, error: 'Question not found' };
    }

    return { success: true, question: data };
  } catch (error) {
    return { success: false, error: 'Failed to fetch question' };
  }
}

// ========================= TEAM PROGRESS & SUBMISSIONS =========================

/**
 * Submit answer for a question (with client-side bcrypt verification)
 * @param {string} teamId - Team ID
 * @param {number} questionId - Question ID
 * @param {string} answer - Submitted answer
 */
export async function submitAnswer(teamId, questionId, answer) {
  try {
    // First get the question to check the hashed answer
    const { data: questionData, error: questionError } = await supabase
      .from('questions')
      .select('answer, points')
      .eq('id', questionId)
      .eq('is_active', true)
      .single();

    if (questionError) {
      return { success: false, error: 'Question not found' };
    }

    // Use bcrypt to compare with the stored hashed answer
    let isCorrect = false;
    try {
      const bcrypt = await import('bcryptjs');
      // Compare the submitted answer with the hashed answer
      isCorrect = await bcrypt.compare(answer.trim(), questionData.answer);
    } catch (bcryptError) {
      console.error('Bcrypt comparison error:', bcryptError);
      return { success: false, error: 'Failed to verify answer' };
    }

    // Now submit the result to the database
    const { data, error } = await supabase.rpc('submit_answer', {
      p_team_id: teamId,
      p_question_id: questionId,
      p_submitted_answer: answer,
      p_is_correct: isCorrect
    });

    if (error) {
      console.error('Error submitting answer:', error);
      return { success: false, error: 'Failed to submit answer' };
    }

    const result = data[0];
    return {
      success: result.success,
      isCorrect: result.is_correct,
      pointsEarned: result.points_earned,
      attempts: result.attempts,
      message: result.message
    };
  } catch (error) {
    console.error('Error submitting answer:', error);
    return { success: false, error: 'Failed to submit answer' };
  }
}

/**
 * Get team progress for specific question
 * @param {string} teamId - Team ID
 * @param {number} questionId - Question ID
 */
export async function getQuestionProgress(teamId, questionId) {
  try {
    const { data, error } = await supabase
      .from('team_progress')
      .select('is_solved, attempts, points_earned, solved_at, last_attempt_at')
      .eq('team_id', teamId)
      .eq('question_id', questionId)
      .single();

    if (error && error.code !== 'PGRST116') {
      return { success: false, error: 'Failed to fetch progress' };
    }

    return { 
      success: true, 
      progress: data || { is_solved: false, attempts: 0, points_earned: 0 } 
    };
  } catch (error) {
    return { success: false, error: 'Failed to fetch progress' };
  }
}

/**
 * Get all progress for a team by track
 * @param {string} teamId - Team ID
 * @param {string} track - Track name (optional)
 */
export async function getTeamProgress(teamId, track = null) {
  try {
    let query = supabase
      .from('team_progress')
      .select(`
        *,
        questions (
          id,
          track,
          difficulty,
          title,
          points,
          order_index
        )
      `)
      .eq('team_id', teamId);

    if (track) {
      query = query.eq('questions.track', track);
    }

    const { data, error } = await query;

    if (error) {
      console.error('Error fetching team progress:', error);
      return { success: false, error: 'Failed to fetch team progress' };
    }

    return { success: true, progress: data };
  } catch (error) {
    return { success: false, error: 'Failed to fetch team progress' };
  }
}

/**
 * Get team progress summary by track and difficulty
 * @param {string} teamId - Team ID
 */
export async function getTeamProgressSummary(teamId) {
  try {
    const { data, error } = await supabase
      .from('team_progress_summary')
      .select('*')
      .eq('team_id', teamId);

    if (error) {
      console.error('Error fetching progress summary:', error);
      return { success: false, error: 'Failed to fetch progress summary' };
    }

    return { success: true, summary: data };
  } catch (error) {
    return { success: false, error: 'Failed to fetch progress summary' };
  }
}

// ========================= LEADERBOARD =========================

/**
 * Get leaderboard
 * @param {number} limit - Number of teams to return
 */
export async function getLeaderboard(limit = 50) {
  try {
    const { data, error } = await supabase
      .from('leaderboard')
      .select('*')
      .limit(limit);

    if (error) {
      console.error('Error fetching leaderboard:', error);
      return { success: false, error: 'Failed to fetch leaderboard' };
    }

    return { success: true, leaderboard: data };
  } catch (error) {
    return { success: false, error: 'Failed to fetch leaderboard' };
  }
}

// ========================= ADMIN FUNCTIONS (Optional) =========================

/**
 * Hash an answer for a question (admin function)
 * @param {number} questionId - Question ID
 */
export async function hashQuestionAnswer(questionId) {
  try {
    // Get current plain text answer
    const { data: questionData, error: questionError } = await supabase
      .from('questions')
      .select('answer')
      .eq('id', questionId)
      .single();

    if (questionError) {
      return { success: false, error: 'Question not found' };
    }

    // Don't hash if already hashed
    if (questionData.answer.startsWith('$2')) {
      return { success: false, error: 'Answer is already hashed' };
    }

    // Hash the answer
    const bcrypt = await import('bcryptjs');
    const hashedAnswer = await bcrypt.hash(questionData.answer, 10);

    // Update with hashed answer
    const { error: updateError } = await supabase
      .from('questions')
      .update({ answer: hashedAnswer })
      .eq('id', questionId);

    if (updateError) {
      return { success: false, error: 'Failed to update question with hashed answer' };
    }

    return { success: true, message: 'Answer successfully hashed' };
  } catch (error) {
    console.error('Error hashing answer:', error);
    return { success: false, error: 'Failed to hash answer' };
  }
}

/**
 * Hash all question answers (admin function)
 * @param {string} track - Optional: hash only specific track
 * @param {string} difficulty - Optional: hash only specific difficulty  
 */
export async function hashAllAnswers(track = null, difficulty = null) {
  try {
    let query = supabase
      .from('questions')
      .select('id, answer')
      .eq('is_active', true);

    if (track) query = query.eq('track', track);
    if (difficulty) query = query.eq('difficulty', difficulty);

    const { data: questions, error } = await query;

    if (error) {
      return { success: false, error: 'Failed to fetch questions' };
    }

    const bcrypt = await import('bcryptjs');
    const results = [];

    for (const question of questions) {
      // Skip if already hashed
      if (question.answer.startsWith('$2')) {
        results.push({ id: question.id, status: 'already_hashed' });
        continue;
      }

      try {
        const hashedAnswer = await bcrypt.hash(question.answer, 10);
        
        const { error: updateError } = await supabase
          .from('questions')
          .update({ answer: hashedAnswer })
          .eq('id', question.id);

        if (updateError) {
          results.push({ id: question.id, status: 'error', error: updateError.message });
        } else {
          results.push({ id: question.id, status: 'hashed' });
        }
      } catch (hashError) {
        results.push({ id: question.id, status: 'error', error: hashError.message });
      }
    }

    return { success: true, results };
  } catch (error) {
    console.error('Error hashing all answers:', error);
    return { success: false, error: 'Failed to hash answers' };
  }
}

/**
 * Add new question (admin function)
 * @param {string} track - Track
 * @param {string} difficulty - Difficulty
 * @param {string} title - Question title
 * @param {string} description - Question description
 * @param {string} answer - Correct answer (will be hashed automatically)
 * @param {number} points - Points for correct answer
 * @param {string[]} hints - Array of hints
 * @param {number} orderIndex - Order within track/difficulty
 * @param {boolean} hashAnswer - Whether to hash the answer (default: true)
 */
export async function addQuestion(track, difficulty, title, description, answer, points, hints = [], orderIndex = null, hashAnswer = true) {
  try {
    let finalAnswer = answer;
    
    // Hash answer if requested
    if (hashAnswer) {
      const bcrypt = await import('bcryptjs');
      finalAnswer = await bcrypt.hash(answer, 10);
    }

    const { data, error } = await supabase.rpc('add_question', {
      p_track: track,
      p_difficulty: difficulty,
      p_title: title,
      p_description: description,
      p_answer: finalAnswer,
      p_points: points,
      p_hints: hints,
      p_order_index: orderIndex
    });

    if (error) {
      console.error('Error adding question:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    return {
      success: result.success,
      questionId: result.question_id,
      message: result.message,
      answerHashed: hashAnswer
    };
  } catch (error) {
    console.error('Error adding question:', error);
    return { success: false, error: 'Failed to add question' };
  }
}


/**
 * Add a new movie for a track
 * @param {string} track - Track name (dsa, ml, systems, dev)
 * @param {string} movieName - Name of the movie
 * @param {Array} hints - Array of hints for the movie
 * @param {number} points - Points for guessing the movie (default 100)
 */
export async function addMovie(track, movieName, hints = [], points = 100) {
  try {
    const { data, error } = await supabase.rpc('add_movie', {
      p_track: track,
      p_movie_name: movieName,
      p_hints: hints,
      p_points: points
    });

    if (error) {
      console.error('Movie addition error:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    return {
      success: result.success,
      movieId: result.movie_id,
      message: result.message
    };
  } catch (error) {
    console.error('Error adding movie:', error);
    return { success: false, error: 'Failed to add movie' };
  }
}

/**
 * Submit movie answer
 * @param {string} teamId - Team UUID
 * @param {number} movieId - Movie ID
 * @param {string} submittedAnswer - User's submitted answer
 */
export async function submitMovieAnswer(teamId, movieId, submittedAnswer) {
  try {
    const { data, error } = await supabase.rpc('submit_movie_answer', {
      p_team_id: teamId,
      p_movie_id: movieId,
      p_submitted_answer: submittedAnswer
    });

    if (error) {
      console.error('Movie answer submission error:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    return {
      success: result.success,
      isCorrect: result.is_correct,
      pointsEarned: result.points_earned,
      attempts: result.attempts,
      message: result.message
    };
  } catch (error) {
    console.error('Error submitting movie answer:', error);
    return { success: false, error: 'Failed to submit movie answer' };
  }
}

/**
 * Get movie for a specific track
 * @param {string} track - Track name (dsa, ml, systems, dev)
 */
export async function getMovieByTrack(track) {
  try {
    const { data, error } = await supabase.rpc('get_movie_by_track', {
      p_track: track
    });

    if (error) {
      console.error('Error fetching movie by track:', error);
      return { success: false, error: error.message };
    }

    return { success: true, movie: data[0] || null };
  } catch (error) {
    console.error('Error getting movie by track:', error);
    return { success: false, error: 'Failed to get movie' };
  }
}

/**
 * Get all movies
 */
export async function getAllMovies() {
  try {
    const { data, error } = await supabase.rpc('get_all_movies');

    if (error) {
      console.error('Error fetching all movies:', error);
      return { success: false, error: error.message };
    }

    return { success: true, movies: data };
  } catch (error) {
    console.error('Error getting all movies:', error);
    return { success: false, error: 'Failed to get movies' };
  }
}

/**
 * Get team's movie progress
 * @param {string} teamId - Team UUID
 */
export async function getTeamMovieProgress(teamId) {
  try {
    const { data, error } = await supabase.rpc('get_team_movie_progress', {
      p_team_id: teamId
    });

    if (error) {
      console.error('Error fetching team movie progress:', error);
      return { success: false, error: error.message };
    }

    return { success: true, movieProgress: data };
  } catch (error) {
    console.error('Error getting team movie progress:', error);
    return { success: false, error: 'Failed to get movie progress' };
  }
}

/**
 * Get enhanced leaderboard data (includes movie progress)
 */
export async function getEnhancedLeaderboard() {
  try {
    const { data, error } = await supabase
      .from('leaderboard')
      .select('*')
      .order('total_score', { ascending: false });

    if (error) {
      console.error('Error fetching enhanced leaderboard:', error);
      return { success: false, error: error.message };
    }

    return { success: true, leaderboard: data };
  } catch (error) {
    console.error('Error getting enhanced leaderboard:', error);
    return { success: false, error: 'Failed to get leaderboard' };
  }
}

export default supabase;