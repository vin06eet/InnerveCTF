import supabase from '../config/supabaseClient';
import bcrypt from 'bcryptjs';

const SALT_ROUNDS = 10;

/**
 * Hash all existing plain text flags in the database
 * This should be run once to convert existing plain text flags to hashes
 */
export async function hashAllFlags() {
  try {
    console.log('🚀 Starting flag hashing process...');

    // Get all questions with their current answers
    const { data: questions, error: fetchError } = await supabase
      .from('questions')
      .select('id, answer, title');

    if (fetchError) {
      console.error('❌ Error fetching questions:', fetchError);
      return { success: false, error: fetchError };
    }

    console.log(`📋 Found ${questions.length} questions to process`);
    
    let processedCount = 0;
    let alreadyHashedCount = 0;
    let errorCount = 0;

    for (const question of questions) {
      try {
        // Check if answer is already hashed (bcrypt hashes start with $2a$, $2b$, etc.)
        if (question.answer.startsWith('$2') && question.answer.length > 50) {
          console.log(`⏭️  Question "${question.title}" (ID: ${question.id}) already hashed, skipping...`);
          alreadyHashedCount++;
          continue;
        }

        console.log(`🔐 Hashing flag for question: "${question.title}" (ID: ${question.id})`);
        console.log(`   Original: ${question.answer}`);
        
        // Hash the plain text answer (convert to lowercase for consistency)
        const hashedAnswer = await bcrypt.hash(question.answer.trim().toLowerCase(), SALT_ROUNDS);
        
        // Update the question with the hashed answer
        const { error: updateError } = await supabase
          .from('questions')
          .update({ answer: hashedAnswer })
          .eq('id', question.id);

        if (updateError) {
          console.error(`❌ Error updating question ${question.id}:`, updateError);
          errorCount++;
        } else {
          console.log(`✅ Successfully hashed flag for question ${question.id}`);
          console.log(`   Hashed: ${hashedAnswer}`);
          processedCount++;
        }
      } catch (error) {
        console.error(`❌ Error processing question ${question.id}:`, error);
        errorCount++;
      }
    }

    const summary = {
      total: questions.length,
      processed: processedCount,
      alreadyHashed: alreadyHashedCount,
      errors: errorCount
    };

    console.log('\n📊 Flag hashing process completed!');
    console.log(`   Total questions: ${summary.total}`);
    console.log(`   ✅ Newly hashed: ${summary.processed}`);
    console.log(`   ⏭️  Already hashed: ${summary.alreadyHashed}`);
    console.log(`   ❌ Errors: ${summary.errors}`);

    return { success: true, summary };
  } catch (error) {
    console.error('❌ Error in hashAllFlags:', error);
    return { success: false, error };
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

// Test function to verify a specific flag
export async function testFlag(questionId, testInput) {
  try {
    const { data: question, error } = await supabase
      .from('questions')
      .select('answer, title')
      .eq('id', questionId)
      .single();

    if (error) {
      console.error('Error fetching question:', error);
      return false;
    }

    const result = await verifyFlag(testInput, question.answer);
    console.log(`🧪 Testing flag for "${question.title}": ${result ? '✅ Correct' : '❌ Incorrect'}`);
    return result;
  } catch (error) {
    console.error('Error testing flag:', error);
    return false;
  }
}