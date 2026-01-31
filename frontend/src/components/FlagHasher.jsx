import React, { useState } from 'react';
import { hashAllFlags, testFlag } from '../utils/hashFlags';
import { toast } from 'react-toastify';

const FlagHasher = () => {
  const [isHashing, setIsHashing] = useState(false);
  const [result, setResult] = useState(null);
  const [testQuestionId, setTestQuestionId] = useState('');
  const [testInput, setTestInput] = useState('');

  const handleHashAll = async () => {
    setIsHashing(true);
    toast.info('Starting flag hashing process...');
    
    try {
      const result = await hashAllFlags();
      setResult(result);
      
      if (result.success) {
        toast.success(`Successfully hashed ${result.summary.processed} flags!`);
      } else {
        toast.error('Failed to hash flags. Check console for details.');
      }
    } catch (error) {
      console.error('Error:', error);
      toast.error('Error hashing flags');
    } finally {
      setIsHashing(false);
    }
  };

  const handleTestFlag = async () => {
    if (!testQuestionId || !testInput) {
      toast.error('Please enter both question ID and test input');
      return;
    }

    try {
      const isCorrect = await testFlag(parseInt(testQuestionId), testInput);
      toast.success(`Flag test: ${isCorrect ? 'CORRECT ✅' : 'INCORRECT ❌'}`);
    } catch (error) {
      console.error('Error testing flag:', error);
      toast.error('Error testing flag');
    }
  };

  return (
    <div className="p-6 bg-gray-900 text-white min-h-screen">
      <h1 className="text-3xl font-bold mb-6">🔐 Flag Hasher</h1>
      
      <div className="mb-8">
        <h2 className="text-xl font-semibold mb-4">Hash All Flags</h2>
        <p className="text-gray-300 mb-4">
          This will convert all plain text flags in the database to secure bcrypt hashes.
        </p>
        <button
          onClick={handleHashAll}
          disabled={isHashing}
          className={`px-6 py-3 rounded-lg font-semibold ${
            isHashing 
              ? 'bg-gray-600 cursor-not-allowed' 
              : 'bg-blue-600 hover:bg-blue-700'
          } transition-colors`}
        >
          {isHashing ? '🔄 Hashing...' : '🚀 Hash All Flags'}
        </button>
      </div>

      {result && (
        <div className="mb-8 p-4 bg-gray-800 rounded-lg">
          <h3 className="text-lg font-semibold mb-2">Results:</h3>
          {result.success ? (
            <div className="text-green-400">
              <p>✅ Success!</p>
              <p>Total questions: {result.summary.total}</p>
              <p>Newly hashed: {result.summary.processed}</p>
              <p>Already hashed: {result.summary.alreadyHashed}</p>
              <p>Errors: {result.summary.errors}</p>
            </div>
          ) : (
            <div className="text-red-400">
              <p>❌ Failed to hash flags</p>
              <p>Check console for error details</p>
            </div>
          )}
        </div>
      )}

      <div className="border-t border-gray-700 pt-8">
        <h2 className="text-xl font-semibold mb-4">🧪 Test Flag Validation</h2>
        <div className="space-y-4">
          <div>
            <label className="block text-sm font-medium mb-2">Question ID:</label>
            <input
              type="number"
              value={testQuestionId}
              onChange={(e) => setTestQuestionId(e.target.value)}
              className="w-full p-3 bg-gray-800 border border-gray-600 rounded-lg"
              placeholder="Enter question ID"
            />
          </div>
          <div>
            <label className="block text-sm font-medium mb-2">Test Input:</label>
            <input
              type="text"
              value={testInput}
              onChange={(e) => setTestInput(e.target.value)}
              className="w-full p-3 bg-gray-800 border border-gray-600 rounded-lg"
              placeholder="Enter flag to test"
            />
          </div>
          <button
            onClick={handleTestFlag}
            className="px-6 py-3 bg-green-600 hover:bg-green-700 rounded-lg font-semibold transition-colors"
          >
            🧪 Test Flag
          </button>
        </div>
      </div>

      <div className="mt-8 p-4 bg-yellow-900/20 border border-yellow-600 rounded-lg">
        <h3 className="text-lg font-semibold mb-2 text-yellow-400">⚠️ Important Notes:</h3>
        <ul className="list-disc pl-6 text-yellow-200 space-y-1">
          <li>This process will permanently replace plain text flags with hashes</li>
          <li>Make sure to backup your database before running this</li>
          <li>All flags will be converted to lowercase before hashing</li>
          <li>Once hashed, you cannot recover the original plain text flags</li>
        </ul>
      </div>
    </div>
  );
};

export default FlagHasher;