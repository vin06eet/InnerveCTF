import React from 'react';
import { Navigate } from 'react-router-dom';
import { useCookies } from 'react-cookie';

const ProtectedRoute = ({ children }) => {
  const [cookies] = useCookies(['userId']);

  // Check if user is authenticated via cookie
  if (!cookies.userId) {
    return <Navigate to="/" replace />;
  }

  return children;
};

export default ProtectedRoute;
