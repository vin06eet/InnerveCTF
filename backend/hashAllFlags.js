import { createClient } from '@supabase/supabase-js';
import bcrypt from 'bcryptjs';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_ANON_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

const SALT_ROUNDS = 10;

/**
 * Hash all existing plain text flags in the database
 * This should be run once to convert existing plain text flags to hashes
 */
async function hashAllFlags() {
  try {
    console.log('Starting flag hashing process...');

    // Get all questions with their current answers
    const { data: questions, error: fetchError } = await supabase
      .from('questions')
      .select('id, answer, title');

    if (fetchError) {
      console.error('Error fetching questions:', fetchError);
      return;
    }

    console.log(`Found ${questions.length} questions to process`);

    for (const question of questions) {
      try {
        // Check if answer is already hashed (bcrypt hashes start with $2a$, $2b$, etc.)
        if (question.answer.startsWith('$2') && question.answer.length > 50) {
          console.log(`Question "${question.title}" (ID: ${question.id}) already hashed, skipping...`);
          continue;
        }

        console.log(`Hashing flag for question: "${question.title}" (ID: ${question.id})`);
        
        // Hash the plain text answer (convert to lowercase for consistency)
        const hashedAnswer = await bcrypt.hash(question.answer.trim().toLowerCase(), SALT_ROUNDS);
        
        // Update the question with the hashed answer
        const { error: updateError } = await supabase
          .from('questions')
          .update({ answer: hashedAnswer })
          .eq('id', question.id);

        if (updateError) {
          console.error(`Error updating question ${question.id}:`, updateError);
        } else {
          console.log(`✅ Successfully hashed flag for question ${question.id}`);
        }
      } catch (error) {
        console.error(`Error processing question ${question.id}:`, error);
      }
    }

    console.log('Flag hashing process completed!');
  } catch (error) {
    console.error('Error in hashAllFlags:', error);
  }
}

/**
 * Hash a new flag before storing it in the database
 * @param {string} plainFlag - The plain text flag
 * @returns {string} - The hashed flag
 */
export async function hashFlag(plainFlag) {
  return await bcrypt.hash(plainFlag.trim().toLowerCase(), SALT_ROUNDS);
}

/**
 * Verify a user's flag input against a hashed flag
 * @param {string} userInput - User's flag input
 * @param {string} hashedFlag - Stored hashed flag
 * @returns {boolean} - Whether the flag is correct
 */
export async function verifyFlag(userInput, hashedFlag) {
  return await bcrypt.compare(userInput.trim().toLowerCase(), hashedFlag);
}

// Run the hashing process if this file is executed directly
if (import.meta.url === `file://${process.argv[1]}`) {
  hashAllFlags();
}

export default { hashAllFlags, hashFlag, verifyFlag };