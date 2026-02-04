import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

const supabase = createClient(supabaseUrl, supabaseKey);


/**
 * Login team using email and password (no Supabase auth)
 * @param {string} email - Team email
 * @param {string} password - Team password
 */
export async function loginTeam(email, password) {
  try {
    // Direct database query to authenticate team
    const { data, error } = await supabase
      .from('users')
      .select('id, email, team_name, password')
      .eq('email', email)
      .single();

    if (error || !data) {
      return { success: false, error: 'Invalid email or password' };
    }

    // Simple password comparison (in production, use proper hashing)
    if (data.password !== password) {
      return { success: false, error: 'Invalid email or password' };
    }

    // Update last login
    await supabase
      .from('users')
      .update({ last_login: new Date().toISOString() })
      .eq('id', data.id);

    return { 
      success: true, 
      team: { 
        id: data.id, 
        email: data.email, 
        team_name: data.team_name 
      } 
    };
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
      .from('users')
      .select('id, email, team_name, created_at, last_login')
      .eq('id', teamId)
      .single();

    if (error) {
      return { success: false, error: 'Team not found' };
    }

    return { success: true, team: data };
  } catch (error) {
    console.error('Get team error:', error);
    return { success: false, error: 'Failed to fetch team data' };
  }
}

export default supabase;