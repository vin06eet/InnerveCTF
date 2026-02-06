import React, { useState, useEffect } from "react";
import { motion } from "framer-motion";
import { useCookies } from "react-cookie";
import { useNavigate, useLocation } from "react-router-dom";
import { Lock, Mail, Users, LogOut, Footprints, ScrollText, Eye, EyeOff } from "lucide-react";
import { loginTeam } from "./config/teamAuth";
import { toast, ToastContainer } from "react-toastify";
import { useRive } from "@rive-app/react-canvas";

function ContestPage() {
  const [cookies, setCookie, removeCookie] = useCookies(["userId"]);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [teamName, setTeamName] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const navigate = useNavigate();
  const location = useLocation();

  useEffect(() => {
    const { pathname, hash } = location;
    if (pathname === "/" && hash === "#login") {
      const loginElement = document.getElementById("login");
      if (loginElement) {
        loginElement.scrollIntoView({ behavior: "smooth" });
      }
    }
  }, [location]);

  const togglePasswordVisibility = () => {
    setShowPassword((prev) => !prev);
  };

  // Rive animation
  const { RiveComponent } = useRive({
    src: "sherlocked/9184-17499-portfolio-remix.riv",
    stateMachines: "State Machine 1",
    autoplay: true,
  });

  const handleSignIn = async () => {
    try {
      if (!email || !password || !teamName) {
        toast.error("Please fill in all fields");
        return;
      }

      const result = await loginTeam(email, password);

      if (!result.success) {
        throw new Error(result.error);
      }

      setCookie("userId", result.team.id, { path: "/" });
      toast.success("Welcome back, Detective!");
      navigate("sherlock");
      window.location.reload();

    } catch (error) {
      console.error('Login error:', error);
      toast.error(error.message || "Invalid credentials. Please check your details and try again.");
    }
  };

  const handleSignOut = async () => {
    try {
      removeCookie("userId", { path: "/" });
      toast.success("You have been logged out successfully.");
      setTimeout(() => {
        navigate("/");
        window.location.reload();
      }, 1000);
    } catch (error) {
      console.error("Error signing out:", error);
      toast.error("Failed to sign out. Please try again.");
    }
  };

  // Check if the button should be enabled
  const isButtonEnabled = () => {
    const now = new Date();

    // Start: Feb 8, 00:00 local time
    const start = new Date('2026-02-01T00:00:00');

    // End: Feb 9, 23:59:59 local time
    const end = new Date('2026-02-09T23:59:59');

    return now >= start && now <= end;
  };


  return (
    <div className="min-h-screen relative flex items-center justify-center px-4 py-12 overflow-hidden">
      {/* Background image with overlay */}
      <div 
        className="absolute inset-0 bg-[url('/src/img.jpg')] bg-cover bg-center"
        style={{ filter: 'brightness(0.3)' }}
      />
      
      {/* Victorian pattern overlay */}
      <div className="absolute inset-0 bg-gradient-to-br from-stone-950/90 via-stone-900/90 to-stone-950/90" />

      {cookies.userId ? (
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          className="relative z-10 bg-stone-900/40 p-8 rounded-xl backdrop-blur-md 
                   border border-amber-900/20 shadow-2xl max-w-md w-full"
        >
          <div className="text-center">
            <Footprints className="w-16 h-16 text-amber-400 mx-auto mb-6 rotate-12" />
            <h1 className="text-3xl font-bold text-amber-100 font-serif mb-4">
              Welcome Back, Detective
            </h1>
            <p className="text-stone-300 mb-8 font-serif italic">
              "The game is afoot. London's mysteries await your return."
            </p>
            <motion.button
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
              onClick={handleSignOut}
              className="bg-gradient-to-r from-red-900/80 to-stone-800/80 text-stone-100 py-4 px-6 
                       rounded-lg transition-all duration-200 flex items-center justify-center gap-2 
                       w-full border border-red-700/20 shadow-lg font-serif"
            >
              <LogOut size={18} />
              <span>Conclude Investigation</span>
            </motion.button>
          </div>
        </motion.div>
      ) : (
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          className="relative z-10 bg-stone-900/40 p-8 rounded-xl 
                    shadow-2xl max-w-4xl w-full"
        >
          {/* Decorative corners */}
          <div className="absolute top-0 left-0 w-32 h-32 border-l-2 border-t-2 border-amber-800/20 rounded-tl-3xl" />
          <div className="absolute bottom-0 right-0 w-32 h-32 border-r-2 border-b-2 border-amber-800/20 rounded-br-3xl" />
          
          {/* Grid Layout - Animation on left, Form on right */}
          <div className="grid md:grid-cols-2 gap-8 items-center">
            {/* Left Side - Rive Animation */}
            <div className="relative">
              <div className="w-full h-96 rounded-lg overflow-hidden">
                <RiveComponent />
              </div>
              <div className="mt-6 text-center">
                <h2 className="text-2xl font-bold text-amber-400 font-serif mb-3">
                  Welcome, Adventurer!
                </h2>
                <p className="text-amber-200/80 font-serif italic leading-relaxed">
                  Step into the shadows of mystery and intrigue. Sharp wits and keen observation will be your greatest allies. But beware... not all clues lead to truth, and danger lurks in every corner!
                </p>
              </div>
            </div>

            {/* Right Side - Form */}
            <div>
              <div className="text-center mb-8">
                <ScrollText className="w-16 h-16 text-amber-400 mx-auto mb-6" />
                <h1 className="text-3xl font-bold text-amber-100 font-serif">
                  Detective Registry
                </h1>
                <p className="text-stone-400 mt-2 font-serif italic text-sm">
                  "Once you eliminate the impossible, whatever remains must be the truth."
                </p>
              </div>

          <form id="login" className="space-y-6 relative">
            <div className="space-y-4">
              <div className="relative">
                <Users className="absolute left-3 top-1/2 transform -translate-y-1/2 text-amber-600/50" size={18} />
                <input
                  type="text"
                  placeholder="Detective Team Name"
                  value={teamName}
                  onChange={(e) => setTeamName(e.target.value)}
                  className="w-full bg-stone-800/50 border border-amber-900/20 rounded-lg py-3 px-10 text-stone-100 placeholder-stone-500 focus:outline-none focus:border-amber-600/50
                           transition-all duration-200"
                />
              </div>
              
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 transform -translate-y-1/2 text-amber-600/50" size={18} />
                <input
                  type="email"
                  placeholder="Team Email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="w-full bg-stone-800/50 border border-amber-900/20 rounded-lg py-3 px-10 
                           text-stone-100 placeholder-stone-500 focus:outline-none focus:border-amber-600/50
                           transition-all duration-200"
                />
              </div>
              
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 transform -translate-y-1/2 text-amber-600/50" size={18} />
                <input
                  type={showPassword ? "text" : "password"}
                  placeholder="Team Password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full bg-stone-800/50 border border-amber-900/20 rounded-lg py-3 px-10 
                           text-stone-100 placeholder-stone-500 focus:outline-none focus:border-amber-600/50
                           transition-all duration-200 pr-10"
                />
                <button
                  type="button"
                  onClick={togglePasswordVisibility}
                  className="absolute right-3 top-1/2 transform -translate-y-1/2 text-amber-600/50 focus:outline-none"
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            <div className="mt-8">
              <motion.button
                type="button"
                onClick={handleSignIn}
                disabled={!isButtonEnabled()}
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                className={`w-full bg-gradient-to-r from-amber-900/80 to-stone-900/80 text-stone-100 
                         py-3 px-6 rounded-lg transition-all duration-200 border border-amber-700/20 
                         shadow-lg font-serif hover:from-amber-800/80 hover:to-stone-800/80 ${!isButtonEnabled() ? 'opacity-50 cursor-not-allowed' : ''}`}
              >
                Enter Investigation
              </motion.button>
            </div>
          </form>
            </div>
          </div>
        </motion.div>
      )}
      
      <ToastContainer
        position="top-right"
        autoClose={3000}
        theme="dark"
        className="backdrop-blur-sm"
        toastClassName="bg-stone-900/90 text-amber-100 border border-amber-900/20"
      />
    </div>
  );
}

export default ContestPage;
