import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

const supabase = createClient(supabaseUrl, supabaseKey);

export async function checkQuestionStatus(teamId, questionId) {
  const { data, error } = await supabase
    .from('team_progress')
    .select('is_solved, attempts')
    .eq('team_id', teamId)
    .eq('question_id', questionId)
    .single();

  if (error && error.code !== 'PGRST116') {
    throw error;
  }

  return data || { is_solved: false, attempts: 0 };
}

export async function handleQuestionAttempt(teamId, questionId, isCorrect, points = 0) {
  try {
    // Get current status
    const status = await checkQuestionStatus(teamId, questionId);
    
    // If already solved, prevent further attempts
    if (status.is_solved) {
      return { error: 'Question already solved', status };
    }

    const newAttempts = (status.attempts || 0) + 1;
    
    // Prepare update data
    const updateData = {
      team_id: teamId,
      question_id: questionId,
      attempts: newAttempts,
      is_solved: isCorrect,
      last_attempt_at: new Date().toISOString()
    };

    if (isCorrect) {
      updateData.solved_at = new Date().toISOString();
      updateData.points_earned = points;
    }

    // Update or insert progress
    const { error: progressError } = await supabase
      .from('team_progress')
      .upsert(updateData, { 
        onConflict: 'team_id,question_id',
        returning: 'minimal' 
      });

    if (progressError) throw progressError;

    // If correct, update leaderboard
    if (isCorrect) {
      await supabase.rpc('update_team_score', {
        p_team_id: teamId,
        p_points: points
      });
    }

    return { success: true, attempts: newAttempts, is_solved: isCorrect };
  } catch (error) {
    console.error('Error handling attempt:', error);
    throw error;
  }
}

// ========================= LEADERBOARD FUNCTIONS =========================

export const fetchLeaderboardData = async (searchQuery = '', trekId = null, limit = 10) => {
  try {
    if (trekId) {
      let query = supabase
        .from('trek_progress')
        .select(`
          id,
          team_id,
          trek_id,
          total_points,
          questions_solved,
          users!inner(team_name),
          treks!inner(name)
        `)
        .eq('trek_id', trekId)
        .order('total_points', { ascending: false })
        .limit(limit);

      if (searchQuery) {
        query = query.ilike('users.team_name', `%${searchQuery}%`);
      }

      const { data, error } = await query;
      if (error) throw error;

      return {
        data: (data || []).map(entry => ({
          id: entry.id,
          team_name: entry.users.team_name,
          total_score: entry.total_points || 0,
          questions_solved: entry.questions_solved || 0,
          trek_name: entry.treks?.name
        }))
      };
    }

    let query = supabase
      .from('leaderboard')
      .select(`
        id,
        team_id,
        total_score,
        questions_solved,
        users!inner(team_name)
      `)
      .order('total_score', { ascending: false })
      .limit(limit);

    if (searchQuery) {
      query = query.ilike('users.team_name', `%${searchQuery}%`);
    }

    const { data, error } = await query;
    if (error) throw error;

    return {
      data: (data || []).map(entry => ({
        id: entry.id,
        team_name: entry.users.team_name,
        total_score: entry.total_score || 0,
        questions_solved: entry.questions_solved || 0
      }))
    };
  } catch (error) {
    console.error('Error fetching leaderboard data:', error);
    throw error;
  }
};

export const initializeLeaderboard = async (teamId) => {
  try {
    const { data, error } = await supabase
      .from('leaderboard')
      .select('id')
      .eq('team_id', teamId)
      .single();

    if (data) return;

    const { error: insertError } = await supabase
      .from('leaderboard')
      .insert([{
        team_id: teamId,
        total_score: 0,
        questions_solved: 0
      }]);

    if (insertError) throw insertError;
  } catch (error) {
    console.error('Error initializing leaderboard:', error);
    throw error;
  }
};

export default supabase;
