import { motion, AnimatePresence } from 'framer-motion';
import { useState, useEffect } from 'react';
import { X, Brain, Award, AlertCircle, CheckCircle2 } from 'lucide-react';
import { toast } from 'react-toastify';
import supabase from '../config/supabaseClient';
import bcrypt from 'bcryptjs';

const MAX_ATTEMPTS = 25;

export default function SingleQuestion({ question, teamId, onClose }) {
  const [answer, setAnswer] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [showError, setShowError] = useState(false);
  const [attempts, setAttempts] = useState(question?.attempts || 0);
  const [isSolved, setIsSolved] = useState(question?.is_solved || false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (isSubmitting || isSolved) return;
    
    if (!answer.trim()) {
      toast.error('Please enter an answer');
      return;
    }

    setIsSubmitting(true);

    try {
      const trimmedAnswer = answer.trim();

      const { data, error } = await supabase.rpc('submit_answer_secure', {
        p_team_id: teamId,
        p_question_id: question.id,
        p_submitted_answer: trimmedAnswer
      });

      if (error) throw error;

      const result = Array.isArray(data) ? data[0] : data;
      if (!result) {
        throw new Error('No response from submit function');
      }
      
      setAttempts(result.attempts ?? attempts + 1);

      if (result.is_correct) {
        setIsSolved(true);
        toast.success(`Correct! +${result.points_earned || question.points} points earned!`);
        setTimeout(() => onClose(), 1500);
      } else {
        setShowError(true);
        setAnswer('');
        const remaining = Math.max(0, MAX_ATTEMPTS - (result.attempts ?? attempts + 1));
        toast.error(result.message || `Incorrect! ${remaining} attempts remaining`, {
          position: 'top-center'
        });
        setTimeout(() => setShowError(false), 500);
      }
    } catch (error) {
      console.error('Error:', error);
      toast.error('Error submitting answer');
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm"
      onClick={onClose}
    >
      <motion.div
        initial={{ scale: 0.9, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        exit={{ scale: 0.9, opacity: 0 }}
        onClick={(e) => e.stopPropagation()}
        className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 border-2 border-amber-900/50 rounded-xl shadow-2xl max-w-2xl w-full max-h-[90vh] overflow-y-auto relative"
      >
        {/* Decorative corners */}
        <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-amber-800/30 rounded-tl-2xl" />
        <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-amber-800/30 rounded-br-2xl" />

        {/* Header */}
        <div className="relative z-10 p-6 border-b border-amber-900/30">
          <button
            onClick={onClose}
            className="absolute top-4 right-4 text-amber-400 hover:text-amber-300 transition-colors"
          >
            <X className="w-6 h-6" />
          </button>
          <div className="flex items-start gap-4">
            <div className="p-3 bg-amber-900/30 rounded-lg">
              <Brain className="w-8 h-8 text-amber-500" />
            </div>
            <div className="flex-1">
              <h2 className="text-2xl font-bold text-amber-400 mb-2 font-serif">Question</h2>
              <div className="flex items-center gap-4 text-sm">
                <span className="flex items-center gap-1 text-amber-300">
                  <Award className="w-4 h-4" />
                  {question.points} Points
                </span>
                {isSolved && (
                  <span className="flex items-center gap-1 text-green-400">
                    <CheckCircle2 className="w-4 h-4" />
                    Solved
                  </span>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* Content */}
        <div className="relative z-10 p-6 space-y-6">
          {/* Question Description */}
          <div className="bg-black/30 border border-amber-900/20 rounded-lg p-4">
            <p className="text-amber-100/90 leading-relaxed font-serif">
              {question.question_text}
            </p>
          </div>

          {/* Answer Form */}
          <motion.form
            onSubmit={handleSubmit}
            animate={showError ? { x: [0, -10, 10, -10, 10, 0] } : {}}
            transition={{ duration: 0.4 }}
            className="space-y-4"
          >
            <div>
              <label className="block text-amber-300 mb-2 font-serif">Your Answer</label>
              <input
                type="text"
                value={answer}
                onChange={(e) => setAnswer(e.target.value)}
                disabled={isSolved}
                className="w-full px-4 py-3 bg-stone-950/50 border border-amber-900/30 rounded-lg text-amber-100 placeholder-amber-700/50 focus:border-amber-500 focus:outline-none focus:ring-2 focus:ring-amber-500/20 disabled:opacity-50 font-serif"
                placeholder="Enter your deduction here..."
              />
            </div>

            {/* Attempts Progress */}
            <div>
              <div className="flex justify-between text-sm text-amber-400 mb-2">
                <span className="font-serif">Attempts: {attempts}/{MAX_ATTEMPTS}</span>
                <span className="font-serif">{MAX_ATTEMPTS - attempts} remaining</span>
              </div>
              <div className="h-2 bg-stone-950 rounded-full overflow-hidden">
                <motion.div
                  initial={{ width: 0 }}
                  animate={{ width: `${(attempts / MAX_ATTEMPTS) * 100}%` }}
                  className={`h-full rounded-full ${
                    attempts >= MAX_ATTEMPTS - 5 ? 'bg-red-600' : 'bg-amber-600'
                  }`}
                />
              </div>
            </div>

            {/* Buttons */}
            <div className="flex gap-3">
              <button
                type="submit"
                disabled={isSubmitting || isSolved}
                className="w-full py-3 px-6 bg-gradient-to-r from-amber-900/80 to-amber-800/80 text-amber-100 font-bold font-serif rounded-lg border border-amber-700/50 hover:from-amber-800 hover:to-amber-700 hover:border-amber-500 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
              >
                {isSubmitting ? 'Submitting...' : isSolved ? 'Correct' : 'Submit'}
              </button>
            </div>
          </motion.form>
        </div>
      </motion.div>
    </motion.div>
  );
}
