import React from 'react';

interface UsernameScreenProps {
  username: string;
  onUsernameChange: (e: React.ChangeEvent<HTMLInputElement>) => void;
  onSubmit: (e: React.FormEvent) => void;
}

export const UsernameScreen: React.FC<UsernameScreenProps> = ({ username, onUsernameChange, onSubmit }) => {
  return (
    <div style={{ 
      padding: '40px 20px', 
      maxWidth: '400px', 
      margin: '60px auto',
      backgroundColor: 'var(--burgundy-50)',
      borderRadius: '8px',
      border: '1px solid var(--burgundy-200)',
      boxShadow: '0 4px 6px rgba(92, 31, 66, 0.1)'
    }}>
      <h1 style={{ 
        color: 'var(--burgundy-600)', 
        textAlign: 'center',
        marginBottom: '30px'
      }}>Enter Username</h1>
      <form onSubmit={onSubmit}>
        <input
          type="text"
          placeholder="Enter username"
          value={username}
          onChange={onUsernameChange}
          maxLength={10}
          style={{ 
            padding: '12px', 
            width: '100%', 
            marginBottom: '16px', 
            fontSize: '16px',
            border: '1px solid var(--burgundy-200)',
            borderRadius: '4px',
            boxSizing: 'border-box',
            color: 'var(--burgundy-600)',
            backgroundColor: 'white'
          }}
        />
        <button 
          type="submit" 
          className="btn-primary"
          style={{ 
            width: '100%',
            fontSize: '16px',
            fontWeight: 'bold',
            padding: '12px'
          }}
        >
          Join Game
        </button>
      </form>
    </div>
  );
};
