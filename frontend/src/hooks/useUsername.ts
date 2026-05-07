import { useState, useEffect } from 'react';

export const useUsername = () => {
  const storedUsername = localStorage.getItem('username') || '';
  const [username, setUsername] = useState(storedUsername);
  const [hasUsername, setHasUsername] = useState(!!storedUsername);

  useEffect(() => {
    const stored = localStorage.getItem('username');
    if (stored) {
      setUsername(stored);
      setHasUsername(true);
    }
  }, []);

  const setNewUsername = (newUsername: string) => {
    if (!newUsername.trim()) return;
    localStorage.setItem('username', newUsername);
    setUsername(newUsername);
    setHasUsername(true);
  };

  const changeUsername = () => {
    localStorage.removeItem('username');
    setHasUsername(false);
    setUsername('');
  };

  return { username, hasUsername, setNewUsername, changeUsername };
};
