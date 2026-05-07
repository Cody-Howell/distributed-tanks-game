import { useEffect, useState } from 'react';
import { Channel } from 'phoenix';
import socket from '../phoenix_channel';

export interface AdminStatus {
  cluster_status: {
    current_node: string;
    all_nodes: string[];
    node_count: number;
    clustered: boolean;
    is_distributed: boolean;
  };
  lobbies: Array<{
    id: string;
    players: Array<{
      id: string;
      username: string;
    }>;
  }>;
}

export const useAdmin = () => {
  const [adminStatus, setAdminStatus] = useState<AdminStatus | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [channel, setChannel] = useState<Channel | undefined>(undefined);
  const [socketConnected, setSocketConnected] = useState(false);

  useEffect(() => {
    // Set up listeners for socket connection state
    const handleOpen = () => {
      console.log('Admin: Socket connected');
      setSocketConnected(true);
    };

    const handleClose = () => {
      console.log('Admin: Socket closed');
      setSocketConnected(false);
    };

    const handleError = (err: unknown) => {
      console.error('Admin: Socket error', err);
      setError('WebSocket connection error');
    };

    socket.onOpen(handleOpen);
    socket.onClose(handleClose);
    socket.onError(handleError);

    // If socket is already connected, set flag immediately
    if (socket.isConnected()) {
      setSocketConnected(true);
    }

    return () => {
      // Note: We don't unsubscribe from socket events as they're global
    };
  }, []);

  // Join admin channel once socket is connected
  useEffect(() => {
    if (!socketConnected) return;

    console.log('Attempting to join admin:status channel');
    const adminChannel = socket.channel('admin:status', {});
    
    adminChannel
      .join()
      .receive('ok', () => {
        console.log('Joined admin:status channel');
        setChannel(adminChannel);
        setError(null);
      })
      .receive('error', (resp) => {
        console.error('Failed to join admin channel:', resp);
        setError('Failed to connect to admin channel');
        setLoading(false);
      })
      .receive('timeout', () => {
        console.error('Join timeout for admin channel');
        setError('Connection timeout');
        setLoading(false);
      });

    return () => {
      if (adminChannel) {
        adminChannel.leave();
      }
    };
  }, [socketConnected]);

  const requestStatus = (chan: Channel) => {
    chan
      .push('request_status', {})
      .receive('ok', (data) => {
        console.log('Received admin status:', data);
        setAdminStatus(data);
        setError(null);
        setLoading(false);
      })
      .receive('error', (err) => {
        console.error('Error fetching admin status:', err);
        setError('Failed to fetch admin status');
        setLoading(false);
      })
      .receive('timeout', () => {
        console.error('Timeout fetching admin status');
        setError('Request timeout');
        setLoading(false);
      });
  };

  // Request status when channel is ready
  useEffect(() => {
    if (!channel) return;

    console.log('Channel ready, requesting initial status');
    requestStatus(channel);

    // Request status every 3 seconds for real-time updates
    const interval = setInterval(() => {
      requestStatus(channel);
    }, 3000);

    return () => clearInterval(interval);
  }, [channel]);

  return {
    adminStatus,
    loading,
    error,
    socketConnected,
    refetch: () => channel && requestStatus(channel),
  };
};
