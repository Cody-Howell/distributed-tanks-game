import { useEffect, useRef, useState, useCallback } from 'react';
import { Channel } from 'phoenix';

/**
 * Custom hook for syncing websocket data without unnecessary rerenders
 * Only rerenders when data actually changes
 */
export const useWebSocketData = <T>(
  channel: Channel | undefined,
  eventName: string,
  initialValue: T,
  selector: (payload: any) => T
) => {
  const dataRef = useRef<T>(initialValue);
  const [, setTrigger] = useState(0);

  // Compare and update data only if it changed
  const updateData = useCallback((newData: T) => {
    if (JSON.stringify(dataRef.current) !== JSON.stringify(newData)) {
      dataRef.current = newData;
      setTrigger(prev => prev + 1); // Minimal state update to trigger rerender
    }
  }, []);

  useEffect(() => {
    if (!channel) return;

    const handleUpdate = (payload: any) => {
      const newData = selector(payload);
      updateData(newData);
    };

    channel.on(eventName, handleUpdate);

    return () => {
      channel.off(eventName);
    };
  }, [channel, eventName, selector, updateData]);

  return dataRef.current;
};
