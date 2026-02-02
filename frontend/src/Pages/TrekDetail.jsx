import React, { useState, useEffect } from 'react';
import { useParams, useLocation, useNavigate } from 'react-router-dom';
import supabase from '../config/supabaseClient';
import { useCookies } from 'react-cookie';
import { motion, AnimatePresence } from 'framer-motion';
import { Lock, Trophy, Target, ArrowLeft, ChevronRight, FileText, ExternalLink, Search } from 'lucide-react';
import SingleQuestion from '../components/SingleQuestion';

export default function TrekDetail() {
  const { trekName } = useParams();
  const location = useLocation();
  const navigate = useNavigate();
  const [cookies, , removeCookie] = useCookies(['userId']);
  const userId = cookies.userId;

  const [trek, setTrek] = useState(null);
  const [leagues, setLeagues] = useState([]);
  const [trekProgress, setTrekProgress] = useState(null);
  const [selectedLeague, setSelectedLeague] = useState(null);
  const [leagueQuestions, setLeagueQuestions] = useState([]);
  const [selectedQuestion, setSelectedQuestion] = useState(null);
  const [loading, setLoading] = useState(true);
  const [loadingQuestions, setLoadingQuestions] = useState(false);
  const [showMovieModal, setShowMovieModal] = useState(false);
  const [movieName, setMovieName] = useState('');
  const [movieSubmitted, setMovieSubmitted] = useState(false);
  const [submittedMovieData, setSubmittedMovieData] = useState(null);
  const [showMovieSuccessModal, setShowMovieSuccessModal] = useState(false);
  const [showMovieRevealModal, setShowMovieRevealModal] = useState(false);
  const userPoints = trekProgress?.total_points || 0;
  const isDSATrek = trek?.name?.toLowerCase() === 'dsa';
  const canUnlockEvidence = userPoints >= 4000;

  useEffect(() => {
    if (!userId) {
      navigate('/auth');
      return;
    }
    fetchTrekDetails();
  }, [trekName, userId]);

  useEffect(() => {
    const validateUser = async () => {
      if (!userId) return;

      const { data, error } = await supabase
        .from('users')
        .select('id')
        .eq('id', userId)
        .maybeSingle();

      if (error || !data) {
        removeCookie('userId', { path: '/' });
        navigate('/auth');
      }
    };

    validateUser();
  }, [userId, removeCookie, navigate]);

  useEffect(() => {
    const checkMovieStatus = async () => {
      if (!trek || !userId) return;

      // Check if user has already submitted for this trek
      const { data } = await supabase
        .from('trek_movies')
        .select('*')
        .eq('team_id', userId)
        .eq('trek_id', trek.id)
        .maybeSingle();

      if (data) {
        setMovieSubmitted(true);
        setSubmittedMovieData(data);
        setShowMovieModal(false);
        setShowMovieSuccessModal(false);
      } else {
        setMovieSubmitted(false);
        setSubmittedMovieData(null);
        setShowMovieModal(false);
        setShowMovieSuccessModal(false);
      }
    };

    checkMovieStatus();
  }, [trek, userId, userPoints]);

  const fetchTrekDetails = async () => {
    try {
      setLoading(true);
      const normalizedTrekName = trekName === 'cp' ? 'ML' : trekName;
      console.log('Fetching trek with name:', normalizedTrekName);
      
      // Fetch trek by name (case-insensitive)
      const { data: trekData, error: trekError } = await supabase
        .from('treks')
        .select('*')
        .ilike('name', normalizedTrekName)
        .single();

      if (trekError) {
        console.error('Trek error:', trekError);
        throw trekError;
      }
      
      console.log('Trek data:', trekData);

      // Fetch leagues for this trek
      const { data: leaguesData, error: leaguesError } = await supabase
        .from('leagues')
        .select('*')
        .eq('trek_id', trekData.id)
        .order('display_order');

      if (leaguesError) {
        console.error('Leagues error:', leaguesError);
        throw leaguesError;
      }
      
      console.log('Leagues data:', leaguesData);

      // Fetch user's progress for this trek
      const { data: progressData, error: progressError } = await supabase
        .from('trek_progress')
        .select('*')
        .eq('team_id', userId)
        .eq('trek_id', trekData.id)
        .maybeSingle();

      if (progressError) throw progressError;

      setTrek(trekData);
      setLeagues(leaguesData);
      setTrekProgress(progressData);
      setLoading(false);
    } catch (error) {
      console.error('Error fetching trek details:', error);
      setLoading(false);
    }
  };

  const handleLeagueSelect = async (league) => {
    const userPoints = trekProgress?.total_points || 0;
    if (userPoints >= league.unlock_points) {
      setSelectedLeague(league);
      setLoadingQuestions(true);
      // Fetch questions for this league
      try {
        const { data: questionsData, error } = await supabase
          .from('questions')
          .select('id, trek_id, league_id, question_text, points, difficulty, display_order')
          .eq('trek_id', trek.id)
          .eq('league_id', league.id)
          .order('display_order');

        if (error) throw error;

        // Fetch user's progress for these questions
        const { data: progressData, error: progressError } = await supabase
          .from('team_progress')
          .select('question_id, is_solved, attempts')
          .eq('team_id', userId)
          .in('question_id', questionsData.map(q => q.id));

        if (progressError) throw progressError;

        // Combine questions with their progress
        const questionsWithProgress = questionsData.map(question => {
          const progress = progressData?.find(p => p.question_id === question.id);
          return {
            ...question,
            is_solved: progress?.is_solved || false,
            attempts: progress?.attempts || 0
          };
        });

        setLeagueQuestions(questionsWithProgress);
      } catch (error) {
        console.error('Error fetching league questions:', error);
        setLeagueQuestions([]);
      } finally {
        setLoadingQuestions(false);
      }
    } else {
      // Show popup for locked league
      const pointsNeeded = league.unlock_points - userPoints;
      alert(`🔒 League Locked!\n\nYou need ${league.unlock_points} points to unlock the ${league.name} League.\n\nCurrent Points: ${userPoints}\nPoints Needed: ${pointsNeeded} more\n\nSolve more clues to unlock this league!`);
    }
  };

  const handleQuestionSelect = (question) => {
    setSelectedQuestion(question);
  };

  const handleCloseQuestion = () => {
    setSelectedQuestion(null);
    // Refresh league questions to update solved status
    if (selectedLeague) {
      handleLeagueSelect(selectedLeague);
    }
  };

  const handleCloseLeague = () => {
    setSelectedLeague(null);
    setLeagueQuestions([]);
    setSelectedQuestion(null);
  };

  const handleMovieSubmit = async () => {
    if (!movieName.trim()) {
      alert('Please enter a movie name');
      return;
    }

    const trekKey = trek?.name?.toLowerCase();
    const normalize = (value) => value.toLowerCase().replace(/[^a-z0-9]/g, '');
    const expectedMovies = {
      dev: ['darkknight', 'thedarkknight'],
      dsa: ['fundrid'],
      ml: ['sunshine'],
      systems: ['inception']
    };
    const isCorrect = expectedMovies[trekKey]?.includes(normalize(movieName.trim()));

    if (!isCorrect) {
      alert('Incorrect movie name. Try again.');
      return;
    }

    try {
      // Get trek mapping for movie/image numbers
      const trekMapping = {
        'dev': { movieNum: 1, imageNum: 1 },
        'dsa': { movieNum: 2, imageNum: 2 },
        'ml': { movieNum: 3, imageNum: 3 },
        'systems': { movieNum: 4, imageNum: 4 }
      };
      
      const mapping = trekMapping[trekKey] || { movieNum: 1, imageNum: 1 };

      // Save to database
      const { data, error } = await supabase
        .from('trek_movies')
        .insert({
          team_id: userId,
          trek_id: trek.id,
          movie_name: movieName.trim(),
          movie_number: mapping.movieNum,
          image_number: mapping.imageNum
        })
        .select()
        .single();

      if (error) throw error;

      setSubmittedMovieData(data);
      setMovieSubmitted(true);
      setShowMovieModal(false);
      setShowMovieSuccessModal(true);
    } catch (error) {
      console.error('Error submitting movie name:', error);
      alert('Submission failed. Please try again or check database permissions.');
    }
  };


  if (loading) {
    return (
      <div className="min-h-screen pt-20" style={{
        backgroundImage: `linear-gradient(to bottom, rgba(0, 0, 0, 0.85), rgba(0, 0, 0, 0.75)), url('/img.jpg')`,
        backgroundSize: 'cover',
        backgroundPosition: 'center',
        backgroundAttachment: 'fixed'
      }}>
        <div className="flex items-center justify-center min-h-screen">
          <div className="text-amber-500 text-2xl font-serif">Loading Trek...</div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen pt-20" style={{
      backgroundImage: `linear-gradient(to bottom, rgba(0, 0, 0, 0.85), rgba(0, 0, 0, 0.75)), url('/img.jpg')`,
      backgroundSize: 'cover',
      backgroundPosition: 'center',
      backgroundAttachment: 'fixed'
    }}>
      <div className="max-w-7xl mx-auto py-12 px-4">
        {/* Back Button */}
        <button
          onClick={() => navigate('/treks')}
          className="mb-6 flex items-center gap-2 text-amber-500 hover:text-amber-400 transition-colors font-serif"
        >
          <ArrowLeft className="w-5 h-5" />
          Back to Treks
        </button>

        {/* Trek Header */}
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          className="text-center mb-12 bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                   backdrop-blur-md border border-amber-900/40 rounded-xl p-8 relative overflow-hidden"
        >
          <div className="absolute inset-0">
            <div className="absolute top-0 left-0 w-32 h-32 border-l-2 border-t-2 border-amber-800/20 rounded-tl-3xl" />
            <div className="absolute bottom-0 right-0 w-32 h-32 border-r-2 border-b-2 border-amber-800/20 rounded-br-3xl" />
          </div>
          
          <h1 className="text-5xl font-bold text-amber-500 mb-4 font-serif relative z-10">
            {trek?.name} Trek
          </h1>
          <p className="text-xl text-amber-200/80 mb-6 font-serif italic relative z-10">
            {trek?.description}
          </p>
          <div className="flex items-center justify-center gap-8 text-lg relative z-10">
            <span className="text-amber-400 flex items-center gap-2 bg-black/30 px-4 py-2 rounded-lg">
              <Trophy className="w-6 h-6 text-amber-500" />
              {userPoints} Points
            </span>
            <span className="text-amber-400 flex items-center gap-2 bg-black/30 px-4 py-2 rounded-lg">
              <Target className="w-6 h-6 text-amber-500" />
              {trekProgress?.questions_solved || 0} Clues Solved
            </span>
          </div>
        </motion.div>

        {isDSATrek ? (
          <div className="bg-gradient-to-b from-stone-900/70 to-stone-950/70 backdrop-blur-md border border-amber-900/40 rounded-xl p-8 relative overflow-hidden">
            <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-amber-800/30 rounded-tl-2xl" />
            <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-amber-800/30 rounded-br-2xl" />

            <div className="flex flex-col md:flex-row items-start md:items-center justify-between gap-6 relative z-10">
              <div className="flex items-start gap-4">
                <div className="w-14 h-14 rounded-full bg-amber-900/30 border border-amber-700/50 flex items-center justify-center">
                  <Search className="w-7 h-7 text-amber-400" />
                </div>
                <div>
                  <h2 className="text-3xl font-bold text-amber-500 font-serif">DSA Case File</h2>
                  <p className="text-amber-200/70 font-serif italic mt-2">
                    No on-site clues for this trek. Follow the external trail to crack the case.
                  </p>
                  <div className="mt-4 text-amber-300/80 text-sm font-serif">
                    Evidence Link:
                    <span className="ml-2 text-amber-400">https://codeforces_contest.com</span>
                  </div>
                </div>
              </div>

              <a
                href="https://codeforces_contest.com"
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-2 bg-gradient-to-r from-amber-900/80 to-amber-800/80
                         text-amber-100 px-5 py-3 rounded-lg font-bold font-serif border border-amber-700/50
                         hover:from-amber-800 hover:to-amber-700 hover:border-amber-500 hover:shadow-lg hover:shadow-amber-600/30
                         transition-all duration-300"
              >
                Open Case File
                <ExternalLink className="w-5 h-5" />
              </a>
            </div>
          </div>
        ) : (
          <>
            {/* Leagues Display - Detective Theme */}
            <div className="space-y-6">
              {leagues.map((league, index) => {
                const isUnlocked = userPoints >= league.unlock_points;
                const isCurrentLeague = trekProgress?.current_league_id === league.id;

                return (
                  <motion.div
                    key={league.id}
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: index * 0.1 }}
                  >
                    <div
                      onClick={() => handleLeagueSelect(league)}
                      className={`relative overflow-hidden rounded-xl ${
                        isUnlocked ? 'cursor-pointer group' : 'cursor-not-allowed opacity-60'
                      }`}
                    >
                      <div className="bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                               backdrop-blur-md border border-amber-900/40 
                               group-hover:border-amber-500/60 group-hover:shadow-2xl group-hover:shadow-amber-900/20
                               transition-all duration-500 p-6">
                        <div className="absolute top-0 left-0 w-20 h-20 border-l-2 border-t-2 border-amber-800/30 rounded-tl-2xl" />
                        <div className="absolute bottom-0 right-0 w-20 h-20 border-r-2 border-b-2 border-amber-800/30 rounded-br-2xl" />
                        
                        <div className="flex items-center justify-between relative z-10">
                          <div className="flex items-center gap-4">
                            <div className={`w-20 h-20 flex items-center justify-center ${!isUnlocked ? 'opacity-50 grayscale' : ''}`}>
                              {league.name.toLowerCase() === 'bronze' && (
                                <img src="/bronze.svg" alt="Bronze" className="w-20 h-20" />
                              )}
                              {league.name.toLowerCase() === 'silver' && (
                                <img src="/silver.svg" alt="Silver" className="w-20 h-20" />
                              )}
                              {league.name.toLowerCase() === 'gold' && (
                                <img src="/gold.svg" alt="Gold" className="w-20 h-20" />
                              )}
                              {!['bronze', 'silver', 'gold'].includes(league.name.toLowerCase()) && (
                                <Trophy className="w-20 h-20 text-amber-500" />
                              )}
                            </div>
                            <div>
                              <h2 className="text-3xl font-bold text-amber-500 mb-2 font-serif group-hover:text-amber-400 transition-colors">
                                {league.name} League
                                {isCurrentLeague && (
                                  <span className="ml-3 text-sm bg-amber-600 text-black px-3 py-1 rounded-full font-sans">
                                    Current
                                  </span>
                                )}
                              </h2>
                              <p className="text-amber-200/70 font-serif italic">{league.description}</p>
                            </div>
                          </div>

                          <div className="text-right">
                            {isUnlocked ? (
                              <div className="flex items-center gap-2 text-amber-400 group-hover:text-amber-300 transition-colors">
                                <span className="text-lg font-bold font-serif">Enter League</span>
                                <ChevronRight className="w-6 h-6" />
                              </div>
                            ) : (
                              <div className="text-center bg-black/30 rounded-lg px-4 py-3 border border-amber-900/30">
                                <div className="text-amber-300/70 text-sm mb-1 font-serif">Unlock at</div>
                                <div className="text-amber-400 font-bold text-lg flex items-center gap-1">
                                  <Target className="w-5 h-5 text-amber-500" />
                                  {league.unlock_points} pts
                                </div>
                                <div className="text-amber-500/60 text-sm mt-1 font-serif">
                                  Need {league.unlock_points - userPoints} more
                                </div>
                              </div>
                            )}
                          </div>
                        </div>
                      </div>
                    </div>
                  </motion.div>
                );
              })}
            </div>

            {/* No Leagues Message */}
            {leagues.length === 0 && (
              <div className="text-center py-12 bg-gradient-to-b from-stone-900/70 to-stone-950/70 backdrop-blur-md border border-amber-900/40 rounded-xl">
                <p className="text-amber-300/70 text-xl font-serif italic">No leagues available for this trek yet...</p>
              </div>
            )}

            {/* Modal for League Questions */}
            <AnimatePresence>
              {selectedLeague && !selectedQuestion && (
                <motion.div
                  initial={{ opacity: 0 }}
                  animate={{ opacity: 1 }}
                  exit={{ opacity: 0 }}
                  className="fixed inset-0 bg-black bg-opacity-90 z-50 flex items-center justify-center p-4"
                  onClick={handleCloseLeague}
                >
                  <motion.div
                    initial={{ scale: 0.9, y: 20 }}
                    animate={{ scale: 1, y: 0 }}
                    exit={{ scale: 0.9, y: 20 }}
                    onClick={(e) => e.stopPropagation()}
                    className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                             backdrop-blur-md border-2 border-amber-900/50 rounded-xl 
                             p-8 max-w-5xl w-full max-h-[90vh] overflow-y-auto relative"
                  >
                    {/* Decorative corners */}
                    <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-amber-800/30 rounded-tl-2xl pointer-events-none" />
                    <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-amber-800/30 rounded-br-2xl pointer-events-none" />
                    
                    <div className="flex items-center justify-between mb-8 relative z-10">
                      <h2 className="text-4xl font-bold text-amber-500 font-serif">
                        {selectedLeague.name} League - Clues
                      </h2>
                      <button
                        onClick={handleCloseLeague}
                        className="text-amber-500 hover:text-amber-400 text-3xl font-bold w-10 h-10 flex items-center justify-center
                                 bg-black/30 rounded-lg border border-amber-900/50 hover:border-amber-500/50 transition-colors"
                      >
                        ✕
                      </button>
                    </div>

                    {/* Questions List */}
                    {loadingQuestions ? (
                      <div className="flex flex-col items-center justify-center py-20 relative z-10">
                        <div className="w-16 h-16 border-4 border-amber-500 border-t-transparent rounded-full animate-spin mb-4"></div>
                        <p className="text-amber-300 text-xl font-serif italic">Loading clues...</p>
                      </div>
                    ) : leagueQuestions.length === 0 ? (
                      <div className="text-center py-12">
                        <p className="text-amber-300/70 text-lg font-serif italic">No clues available in this league yet...</p>
                      </div>
                    ) : (
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 relative z-10">
                      {leagueQuestions.map((question) => (
                        <motion.div
                          key={question.id}
                          initial={{ opacity: 0, y: 10 }}
                          animate={{ opacity: 1, y: 0 }}
                          className={`bg-gradient-to-b from-black/40 to-black/60 border-2 rounded-lg p-6 
                                    ${question.is_solved 
                                      ? 'border-amber-600/70 bg-amber-950/20' 
                                      : 'border-amber-900/40 hover:border-amber-500/60'} 
                                    transition-all duration-300 group cursor-pointer relative overflow-hidden`}
                          onClick={() => handleQuestionSelect(question)}
                        >
                          {/* Decorative corner */}
                          <div className="absolute top-0 left-0 w-12 h-12 border-l border-t border-amber-800/40 rounded-tl-lg" />
                          
                          <div className="flex items-start gap-3 mb-4">
                            <FileText className={`w-6 h-6 mt-1 ${question.is_solved ? 'text-amber-400' : 'text-amber-600'}`} />
                            <div className="flex-1">
                              <h3 className="text-xl font-bold text-amber-400 mb-2 font-serif group-hover:text-amber-300 transition-colors">
                                {question.question_text}
                              </h3>
                              <p className="text-amber-200/60 text-sm font-serif italic line-clamp-2">
                                {question.question_text}
                              </p>
                            </div>
                          </div>

                          <div className="flex items-center justify-between mt-4 pt-4 border-t border-amber-900/30">
                            <div className="flex items-center gap-4">
                              <span className="text-amber-500 font-bold flex items-center gap-1">
                                <Trophy className="w-4 h-4" />
                                {question.points} pts
                              </span>
                              {question.is_solved && (
                                <span className="bg-amber-600 text-black text-xs px-2 py-1 rounded font-bold">
                                  SOLVED
                                </span>
                              )}
                              {question.attempts > 0 && !question.is_solved && (
                                <span className="text-amber-500/70 text-xs">
                                  {question.attempts} attempt{question.attempts > 1 ? 's' : ''}
                                </span>
                              )}
                            </div>
                            
                            <button className="bg-gradient-to-r from-amber-900/80 to-amber-800/80 
                                           text-amber-100 px-4 py-2 rounded-lg font-bold font-serif
                                           border border-amber-700/50
                                           group-hover:from-amber-800 group-hover:to-amber-700 
                                           group-hover:border-amber-500 group-hover:shadow-lg group-hover:shadow-amber-600/30
                                           transition-all duration-300">
                              {question.is_solved ? 'Review' : 'Solve'}
                            </button>
                          </div>
                        </motion.div>
                      ))}
                      </div>
                    )}
                  </motion.div>
                </motion.div>
              )}
            </AnimatePresence>

            {/* Modal for Single Question */}
            <AnimatePresence>
              {selectedQuestion && (
                <SingleQuestion
                  question={selectedQuestion}
                  teamId={userId}
                  onClose={handleCloseQuestion}
                />
              )}
            </AnimatePresence>
          </>
        )}

        {/* Evidence Unlock Button - Visible after 4000 points if not submitted */}
        {canUnlockEvidence && !movieSubmitted && (
          <div className="mt-8 bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                       backdrop-blur-md border border-amber-900/40 rounded-xl p-6">
            <div className="flex flex-col md:flex-row items-center justify-between gap-4">
              <div>
                <h4 className="text-2xl font-bold text-amber-500 font-serif">Evidence Ready to Unlock</h4>
                <p className="text-amber-300/70 font-serif italic mt-1">
                  You have crossed 4000 points in the {trek?.name} trek. Enter the movie name to unlock evidence.
                </p>
              </div>
              <button
                onClick={() => setShowMovieModal(true)}
                className="px-5 py-3 rounded-lg bg-gradient-to-r from-amber-900/80 to-amber-800/80
                         text-amber-100 font-bold font-serif border border-amber-700/50
                         hover:from-amber-800 hover:to-amber-700 hover:border-amber-500
                         hover:shadow-lg hover:shadow-amber-600/30 transition-all duration-300"
              >
                Unlock Evidence
              </button>
            </div>
          </div>
        )}

        {/* Movie Name Modal - Sherlock Theme */}
        <AnimatePresence>
          {showMovieModal && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="fixed inset-0 bg-black bg-opacity-90 z-50 flex items-center justify-center p-4"
              onClick={() => {}}
            >
              <motion.div
                initial={{ scale: 0.9, y: 20 }}
                animate={{ scale: 1, y: 0 }}
                exit={{ scale: 0.9, y: 20 }}
                onClick={(e) => e.stopPropagation()}
                className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                         backdrop-blur-md border-2 border-amber-600/70 rounded-xl 
                         p-8 max-w-2xl w-full relative shadow-2xl shadow-amber-900/30"
              >
                {/* Decorative corners - Sherlock style */}
                <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-amber-700/50 rounded-tl-2xl pointer-events-none" />
                <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-amber-700/50 rounded-br-2xl pointer-events-none" />
                <div className="absolute top-0 right-0 w-16 h-16 border-r-2 border-t-2 border-amber-800/30 rounded-tr-2xl pointer-events-none" />
                <div className="absolute bottom-0 left-0 w-16 h-16 border-l-2 border-b-2 border-amber-800/30 rounded-bl-2xl pointer-events-none" />
                
                <div className="text-center mb-8 relative z-10">
                  <div className="mb-4 flex justify-center">
                    <Trophy className="w-20 h-20 text-amber-500 animate-pulse" />
                  </div>
                  <h2 className="text-4xl font-bold text-amber-500 font-serif mb-3">
                    Congratulations, Detective!
                  </h2>
                  <p className="text-xl text-amber-300 font-serif italic mb-2">
                    You've reached 4000 points in the {trek?.name} Trek!
                  </p>
                  <p className="text-amber-200/70 font-serif">
                    "Elementary! You've proven your deductive prowess."
                  </p>
                </div>

                {/* Movie Input Section */}
                <div className="bg-black/40 rounded-lg p-6 mb-6 border border-amber-900/50 relative z-10">
                  <label className="block text-amber-400 text-lg font-bold mb-3 font-serif">
                    Enter the Detective's Favorite Movie:
                  </label>
                  <input
                    type="text"
                    value={movieName}
                    onChange={(e) => setMovieName(e.target.value)}
                    placeholder="Type the movie name here..."
                    className="w-full px-4 py-3 bg-stone-950/80 border-2 border-amber-800/50 
                             rounded-lg text-amber-100 placeholder-amber-700/50 
                             focus:border-amber-500 focus:outline-none focus:ring-2 focus:ring-amber-600/30
                             font-serif text-lg transition-all"
                    onKeyPress={(e) => {
                      if (e.key === 'Enter') {
                        handleMovieSubmit();
                      }
                    }}
                  />
                  <p className="text-amber-500/60 text-sm mt-2 font-serif italic">
                    "The game is afoot! What cinematic mystery shall we unveil?"
                  </p>
                </div>

                {/* Submit Button */}
                <button
                  onClick={handleMovieSubmit}
                  className="w-full py-4 rounded-lg bg-gradient-to-r from-amber-800 to-amber-700 
                           text-amber-100 font-bold text-lg font-serif border-2 border-amber-600
                           hover:from-amber-700 hover:to-amber-600 hover:border-amber-500
                           hover:shadow-lg hover:shadow-amber-600/50
                           transition-all duration-300 relative z-10"
                >
                  Submit and Unlock Mystery
                </button>

                {/* Decorative quote */}
                <div className="mt-6 text-center text-amber-300/50 text-sm font-serif italic relative z-10">
                  "When you have eliminated the impossible, whatever remains,<br />
                  however improbable, must be the truth." - Sherlock Holmes
                </div>
              </motion.div>
            </motion.div>
          )}
        </AnimatePresence>
        {/* Movie Success Modal - After Correct Submission */}
        <AnimatePresence>
          {showMovieSuccessModal && movieSubmitted && submittedMovieData && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="fixed inset-0 bg-black bg-opacity-90 z-50 flex items-center justify-center p-4"
              onClick={() => setShowMovieSuccessModal(false)}
            >
              <motion.div
                initial={{ scale: 0.9, y: 20 }}
                animate={{ scale: 1, y: 0 }}
                exit={{ scale: 0.9, y: 20 }}
                onClick={(e) => e.stopPropagation()}
                className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                         backdrop-blur-md border-2 border-amber-600/70 rounded-xl 
                         p-8 max-w-2xl w-full relative shadow-2xl shadow-amber-900/30"
              >
                <div className="text-center mb-6">
                  <h3 className="text-3xl font-bold text-amber-500 font-serif">Submission Verified</h3>
                  <p className="text-amber-300/80 font-serif italic mt-2">
                    Evidence unlocked for the {trek?.name} trek.
                  </p>
                </div>
                <div className="bg-black/40 rounded-lg p-6 border border-amber-900/50">
                  <p className="text-amber-300 text-lg mb-3 font-serif">
                    <span className="text-amber-500 font-bold">Movie Name:</span> {submittedMovieData.movie_name}
                  </p>
                  <p className="text-amber-300 text-lg mb-3 font-serif">
                    <span className="text-amber-500 font-bold">Unlocked:</span> Movie {submittedMovieData.movie_number}
                  </p>
                  <p className="text-amber-300 text-lg font-serif">
                    <span className="text-amber-500 font-bold">Mystery Image:</span> Image {submittedMovieData.image_number}
                  </p>
                </div>
                <div className="mt-6 flex items-center justify-center">
                  <button
                    onClick={() => {
                      setShowMovieSuccessModal(false);
                      setShowMovieRevealModal(true);
                    }}
                    className="px-6 py-3 rounded-lg bg-gradient-to-r from-amber-800 to-amber-700 
                             text-amber-100 font-bold font-serif border-2 border-amber-600
                             hover:from-amber-700 hover:to-amber-600 hover:border-amber-500
                             hover:shadow-lg hover:shadow-amber-600/50 transition-all duration-300"
                  >
                    View Evidence
                  </button>
                </div>
              </motion.div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Movie Evidence Button - Always visible after submission */}
        {movieSubmitted && submittedMovieData && (
          <div className="mt-8 bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                       backdrop-blur-md border border-amber-900/40 rounded-xl p-6">
            <div className="flex flex-col md:flex-row items-center justify-between gap-4">
              <div>
                <h4 className="text-2xl font-bold text-amber-500 font-serif">Evidence Unlocked</h4>
                <p className="text-amber-300/70 font-serif italic mt-1">
                  View the movie image fragment you unlocked.
                </p>
              </div>
              <button
                onClick={() => setShowMovieRevealModal(true)}
                className="px-5 py-3 rounded-lg bg-gradient-to-r from-amber-900/80 to-amber-800/80
                         text-amber-100 font-bold font-serif border border-amber-700/50
                         hover:from-amber-800 hover:to-amber-700 hover:border-amber-500
                         hover:shadow-lg hover:shadow-amber-600/30 transition-all duration-300"
              >
                View Evidence
              </button>
            </div>
          </div>
        )}

        {/* Movie Evidence Modal */}
        <AnimatePresence>
          {showMovieRevealModal && submittedMovieData && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="fixed inset-0 bg-black bg-opacity-90 z-50 flex items-center justify-center p-4"
              onClick={() => setShowMovieRevealModal(false)}
            >
              <motion.div
                initial={{ scale: 0.95, y: 20 }}
                animate={{ scale: 1, y: 0 }}
                exit={{ scale: 0.95, y: 20 }}
                onClick={(e) => e.stopPropagation()}
                className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                         backdrop-blur-md border-2 border-amber-600/70 rounded-xl 
                         p-8 max-w-3xl w-full relative"
              >
                <div className="flex items-center justify-between mb-6">
                  <h3 className="text-3xl font-bold text-amber-500 font-serif">
                    🎬 Detective Evidence
                  </h3>
                  <button
                    onClick={() => setShowMovieRevealModal(false)}
                    className="text-amber-500 hover:text-amber-400 text-2xl font-bold w-10 h-10 flex items-center justify-center
                             bg-black/30 rounded-lg border border-amber-900/50 hover:border-amber-500/50 transition-colors"
                  >
                    ✕
                  </button>
                </div>

                <div className="bg-black/40 rounded-lg p-6 border border-amber-900/50">
                  <p className="text-amber-300 text-lg mb-3 font-serif">
                    <span className="text-amber-500 font-bold">Movie Name:</span> {submittedMovieData.movie_name}
                  </p>
                  <p className="text-amber-300 text-lg mb-3 font-serif">
                    <span className="text-amber-500 font-bold">Unlocked:</span> Movie {submittedMovieData.movie_number}
                  </p>
                  <p className="text-amber-300 text-lg font-serif">
                    <span className="text-amber-500 font-bold">Mystery Image:</span> Image {submittedMovieData.image_number}
                  </p>

                  <div className="mt-6 flex items-center justify-center">
                    <div className="group relative w-64 h-40 perspective-[1000px]">
                      <div
                        className="relative w-full h-full transition-transform duration-700 group-hover:[transform:rotateY(180deg)]"
                        style={{
                          transformStyle: 'preserve-3d'
                        }}
                      >
                        <div
                          className="absolute inset-0 rounded-lg border-2 border-amber-700/60 overflow-hidden"
                          style={{
                            backfaceVisibility: 'hidden'
                          }}
                        >
                          <img
                            src="/img.jpg"
                            alt="Movie preview"
                            className="w-full h-full object-cover"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/20 to-transparent" />
                          <div className="absolute bottom-2 left-2 text-amber-200 text-xs font-serif">
                            Movie Image (Preview)
                          </div>
                        </div>

                        <div
                          className="absolute inset-0 rounded-lg border-2 border-amber-700/60 flex items-center justify-center"
                          style={{
                            transform: 'rotateY(180deg)',
                            backfaceVisibility: 'hidden',
                            backgroundImage:
                              'repeating-linear-gradient(45deg, rgba(212,175,55,0.35) 0 6px, rgba(0,0,0,0.9) 6px 12px)'
                          }}
                        >
                          <div className="w-24 h-24 bg-amber-200/20 border border-amber-600/50 rounded-md flex items-center justify-center">
                            <div className="text-amber-300 text-xs font-serif tracking-widest">QR 1/4</div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                  <div className="mt-3 text-amber-400/60 text-xs font-serif italic text-center">
                    Hover to reveal the clue fragment.
                  </div>
                  <div className="mt-6 p-4 bg-amber-950/30 rounded-lg border border-amber-800/40">
                    <p className="text-amber-400/70 font-serif italic">
                      "The case is solved! Your deduction has unlocked exclusive content."
                    </p>
                  </div>
                </div>
              </motion.div>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </div>
  );
}
