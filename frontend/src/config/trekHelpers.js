// supabaseClient1.js - Add this function for trek-based question submission

import { supabase } from './supabaseClient';

/**
 * Handle question attempt for trek-based system
 * @param {number} teamId - The team ID
 * @param {number} questionId - The question ID
 * @param {number} trekId - The trek ID
 * @param {boolean} isCorrect - Whether the answer is correct
 * @param {number} pointsAwarded - Points to award if correct
 * @returns {object} Result with attempts count and any errors
 */
export async function handleTrekQuestionAttempt(teamId, questionId, trekId, isCorrect, pointsAwarded) {
  try {
    // First, check current progress
    const { data: currentProgress, error: fetchError } = await supabase
      .from('team_progress')
      .select('*')
      .eq('team_id', teamId)
      .eq('question_id', questionId)
      .maybeSingle();

    if (fetchError) throw fetchError;

    const currentAttempts = currentProgress?.attempts || 0;
    const MAX_ATTEMPTS = 25;

    // Check if already solved
    if (currentProgress?.is_solved) {
      return { error: 'Question already solved', attempts: currentAttempts };
    }

    // Check max attempts
    if (currentAttempts >= MAX_ATTEMPTS) {
      return { error: 'Maximum attempts reached', attempts: currentAttempts };
    }

    const newAttempts = currentAttempts + 1;

    if (isCorrect) {
      // Update progress as solved
      const { error: updateError } = await supabase
        .from('team_progress')
        .upsert({
          team_id: teamId,
          question_id: questionId,
          trek_id: trekId,
          attempts: newAttempts,
          is_solved: true,
          points_earned: pointsAwarded,
          solved_at: new Date().toISOString(),
          last_attempt_at: new Date().toISOString()
        });

      if (updateError) throw updateError;

      // Call RPC function to update scores and league progression
      const { error: rpcError } = await supabase.rpc('update_team_score', {
        p_team_id: teamId,
        p_trek_id: trekId,
        p_points: pointsAwarded
      });

      if (rpcError) throw rpcError;

      return { 
        success: true, 
        attempts: newAttempts, 
        pointsEarned: pointsAwarded 
      };
    } else {
      // Just increment attempts
      const { error: updateError } = await supabase
        .from('team_progress')
        .upsert({
          team_id: teamId,
          question_id: questionId,
          trek_id: trekId,
          attempts: newAttempts,
          is_solved: false,
          points_earned: 0,
          last_attempt_at: new Date().toISOString()
        });

      if (updateError) throw updateError;

      return { 
        success: false, 
        attempts: newAttempts,
        remainingAttempts: MAX_ATTEMPTS - newAttempts
      };
    }
  } catch (error) {
    console.error('Error in handleTrekQuestionAttempt:', error);
    return { error: error.message };
  }
}

/**
 * Get team's progress in a specific trek
 * @param {number} teamId - The team ID
 * @param {number} trekId - The trek ID
 * @returns {object} Trek progress data
 */
export async function getTrekProgress(teamId, trekId) {
  try {
    const { data, error } = await supabase
      .from('trek_progress')
      .select(`
        *,
        leagues:current_league_id (
          id,
          name,
          color,
          unlock_points
        )
      `)
      .eq('team_id', teamId)
      .eq('trek_id', trekId)
      .maybeSingle();

    if (error) throw error;
    return { data, error: null };
  } catch (error) {
    console.error('Error fetching trek progress:', error);
    return { data: null, error: error.message };
  }
}

/**
 * Check if a league is unlocked for a team
 * @param {number} teamId - The team ID
 * @param {number} trekId - The trek ID
 * @param {number} leagueId - The league ID to check
 * @returns {boolean} Whether the league is unlocked
 */
export async function isLeagueUnlocked(teamId, trekId, leagueId) {
  try {
    // Get team's points in this trek
    const { data: progress } = await supabase
      .from('trek_progress')
      .select('total_points')
      .eq('team_id', teamId)
      .eq('trek_id', trekId)
      .maybeSingle();

    const userPoints = progress?.total_points || 0;

    // Get league unlock requirement
    const { data: league } = await supabase
      .from('leagues')
      .select('unlock_points')
      .eq('id', leagueId)
      .single();

    return userPoints >= (league?.unlock_points || 0);
  } catch (error) {
    console.error('Error checking league unlock:', error);
    return false;
  }
}

/**
 * Get all unlocked leagues for a team in a trek
 * @param {number} teamId - The team ID
 * @param {number} trekId - The trek ID
 * @returns {array} Array of unlocked league IDs
 */
export async function getUnlockedLeagues(teamId, trekId) {
  try {
    // Get team's points in this trek
    const { data: progress } = await supabase
      .from('trek_progress')
      .select('total_points')
      .eq('team_id', teamId)
      .eq('trek_id', trekId)
      .maybeSingle();

    const userPoints = progress?.total_points || 0;

    // Get all leagues for this trek that are unlocked
    const { data: leagues } = await supabase
      .from('leagues')
      .select('*')
      .eq('trek_id', trekId)
      .lte('unlock_points', userPoints)
      .order('display_order');

    return leagues || [];
  } catch (error) {
    console.error('Error fetching unlocked leagues:', error);
    return [];
  }
}
