import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

const supabase = createClient(supabaseUrl, supabaseKey, {
  auth: {
    persistSession: true,
    storageKey: 'innervectf-auth'
  }
});

// ========================= USER AUTHENTICATION (Teams) =========================

/**
 * Register a new team/user
 * @param {string} teamName - Unique team name
 * @param {string} email - Team leader's email
 * @param {string} password - Team password
 */
export async function registerUser(teamName, email, password) {
  try {
    const { data, error } = await supabase.rpc('register_user', {
      p_team_name: teamName,
      p_email: email,
      p_password: password
    });

    if (error) {
      console.error('User registration error:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    if (!result.success) {
      return { success: false, error: result.message };
    }

    // Get the created user data
    const { data: userData, error: userError } = await supabase
      .from('users')
      .select('id, team_name, email, total_score, created_at')
      .eq('id', result.user_id)
      .single();

    if (userError) {
      return { success: false, error: 'Registration successful but failed to fetch user data' };
    }

    return { success: true, user: userData };
  } catch (error) {
    console.error('Registration error:', error);
    return { success: false, error: 'Failed to register user' };
  }
}

/**
 * Authenticate a team/user
 * @param {string} email - Team leader's email
 * @param {string} password - Team password
 */
export async function authenticateUser(email, password) {
  try {
    const { data, error } = await supabase.rpc('authenticate_user', {
      p_email: email,
      p_password: password
    });

    if (error) {
      console.error('Authentication error:', error);
      return { success: false, error: error.message };
    }

    const result = data[0];
    if (!result.success) {
      return { success: false, error: result.message };
    }

    return { 
      success: true, 
      user: { 
        id: result.user_id, 
        team_name: result.team_name 
      } 
    };
  } catch (error) {
    console.error('Authentication error:', error);
    return { success: false, error: 'Failed to authenticate' };
  }
}

// ========================= TREK MANAGEMENT =========================

/**
 * Get all treks
 */
export async function getAllTreks() {
  try {
    const { data, error } = await supabase
      .from('treks')
      .select('*')
      .eq('is_active', true)
      .order('display_order');

    if (error) throw error;
    return { success: true, treks: data };
  } catch (error) {
    console.error('Error fetching treks:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get leagues for a specific trek
 * @param {number} trekId - Trek ID
 */
export async function getLeaguesByTrek(trekId) {
  try {
    const { data, error } = await supabase
      .from('leagues')
      .select('*')
      .eq('trek_id', trekId)
      .eq('is_active', true)
      .order('display_order');

    if (error) throw error;
    return { success: true, leagues: data };
  } catch (error) {
    console.error('Error fetching leagues:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get questions for a specific trek and league
 * @param {number} trekId - Trek ID
 * @param {number} leagueId - League ID
 */
export async function getQuestionsByTrekLeague(trekId, leagueId) {
  try {
    const { data, error } = await supabase
      .from('questions')
      .select('*')
      .eq('trek_id', trekId)
      .eq('league_id', leagueId)
      .eq('is_active', true)
      .order('display_order');

    if (error) throw error;
    return { success: true, questions: data };
  } catch (error) {
    console.error('Error fetching questions:', error);
    return { success: false, error: error.message };
  }
}

// ========================= PROGRESS MANAGEMENT =========================

/**
 * Submit answer for a question
 * @param {number} teamId - Team ID
 * @param {number} questionId - Question ID
 * @param {string} submittedAnswer - Submitted answer
 * @param {boolean} isCorrect - Whether answer is correct (verified client-side)
 */
export async function submitAnswer(teamId, questionId, submittedAnswer, isCorrect) {
  try {
    const { data, error } = await supabase.rpc('submit_answer', {
      p_team_id: teamId,
      p_question_id: questionId,
      p_submitted_answer: submittedAnswer,
      p_is_correct: isCorrect
    });

    if (error) {
      console.error('Answer submission error:', error);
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
    console.error('Error submitting answer:', error);
    return { success: false, error: 'Failed to submit answer' };
  }
}

/**
 * Get team progress for a specific trek
 * @param {number} teamId - Team ID
 * @param {number} trekId - Trek ID
 */
export async function getTrekProgress(teamId, trekId) {
  try {
    const { data, error } = await supabase
      .from('trek_progress')
      .select('*')
      .eq('team_id', teamId)
      .eq('trek_id', trekId)
      .single();

    if (error && error.code !== 'PGRST116') throw error; // Ignore "No rows" error
    return { success: true, progress: data || null };
  } catch (error) {
    console.error('Error fetching trek progress:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get team progress for all treks
 * @param {number} teamId - Team ID
 */
export async function getAllTrekProgress(teamId) {
  try {
    const { data, error } = await supabase
      .from('trek_progress')
      .select('*')
      .eq('team_id', teamId);

    if (error) throw error;
    return { success: true, progress: data };
  } catch (error) {
    console.error('Error fetching all trek progress:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get question progress for a team
 * @param {number} teamId - Team ID
 * @param {Array} questionIds - Array of question IDs (optional)
 */
export async function getQuestionProgress(teamId, questionIds = null) {
  try {
    let query = supabase
      .from('team_progress')
      .select('*')
      .eq('team_id', teamId);
    
    if (questionIds && questionIds.length > 0) {
      query = query.in('question_id', questionIds);
    }

    const { data, error } = await query;
    if (error) throw error;
    return { success: true, progress: data };
  } catch (error) {
    console.error('Error fetching question progress:', error);
    return { success: false, error: error.message };
  }
}

// ========================= MOVIE MANAGEMENT =========================

/**
 * Submit movie name for a trek
 * @param {number} teamId - Team ID
 * @param {number} trekId - Trek ID
 * @param {string} movieName - Movie name
 * @param {number} movieNumber - Movie number
 * @param {number} imageNumber - Image number
 */
export async function submitMovieName(teamId, trekId, movieName, movieNumber, imageNumber) {
  try {
    const { data, error } = await supabase
      .from('trek_movies')
      .insert({
        team_id: teamId,
        trek_id: trekId,
        movie_name: movieName,
        movie_number: movieNumber,
        image_number: imageNumber
      })
      .select()
      .single();

    if (error) throw error;
    return { success: true, movieSubmission: data };
  } catch (error) {
    console.error('Error submitting movie:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get movie submission for a team and trek
 * @param {number} teamId - Team ID
 * @param {number} trekId - Trek ID
 */
export async function getMovieSubmission(teamId, trekId) {
  try {
    const { data, error } = await supabase
      .from('trek_movies')
      .select('*')
      .eq('team_id', teamId)
      .eq('trek_id', trekId)
      .single();

    if (error && error.code !== 'PGRST116') throw error; // Ignore "No rows" error
    return { success: true, submission: data || null };
  } catch (error) {
    console.error('Error fetching movie submission:', error);
    return { success: false, error: error.message };
  }
}

// ========================= LEADERBOARD =========================

/**
 * Get leaderboard data
 */
export async function getLeaderboard() {
  try {
    const { data, error } = await supabase
      .from('leaderboard_view')
      .select('*');

    if (error) throw error;
    return { success: true, leaderboard: data };
  } catch (error) {
    console.error('Error fetching leaderboard:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Update team score (for compatibility)
 * @param {number} teamId - Team ID
 * @param {number} points - Points to add
 */
export async function updateTeamScore(teamId, points) {
  try {
    const { data, error } = await supabase.rpc('update_team_score', {
      p_team_id: teamId,
      p_points: points
    });

    if (error) throw error;
    return { success: true };
  } catch (error) {
    console.error('Error updating team score:', error);
    return { success: false, error: error.message };
  }
}

export default supabase;