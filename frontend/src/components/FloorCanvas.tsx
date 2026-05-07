import { useEffect, useRef, useState } from 'react';
import { getHeightAt } from '../utils/floorInterpolation';

interface Point {
  x: number;
  y: number;
}

interface Player {
  username: string;
  angle: number;
  pos: number;
  points: number;
  shoot_timeout: number;
}

interface Bullet {
  pos: { x: number; y: number };
}

interface FloorCanvasProps {
  floor: Point[] | null;
  players?: Player[];
  bullets?: Bullet[];
  width?: number;
  height?: number;
  debugInfo?: {
    angle: number;
    power: number;
    canShoot: boolean;
  } | null;
}

export const FloorCanvas = ({ floor, players = [], bullets = [], width = 1200, height = 600, debugInfo = null }: FloorCanvasProps) => {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const [displayWidth, setDisplayWidth] = useState(width);

  useEffect(() => {
    const handleResize = () => {
      const newWidth = Math.max(window.innerWidth - 40, width); // 40px padding (20px on each side)
      setDisplayWidth(newWidth);
    };

    handleResize();
    window.addEventListener('resize', handleResize);
    return () => window.removeEventListener('resize', handleResize);
  }, [width]);

  useEffect(() => {
    if (!canvasRef.current || !floor || floor.length === 0) {
      console.warn('Canvas not ready or floor data missing:', { floor: floor?.length, canvasRef: !!canvasRef.current });
      return;
    }

    const canvas = canvasRef.current;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    // Clear canvas with dark background
    ctx.fillStyle = '#1a1a2e';
    ctx.fillRect(0, 0, displayWidth, height);

    // Use absolute Y values (0-700), constrain to canvas height
    const MAX_Y = 700;

    // Draw grid lines
    ctx.strokeStyle = '#3a3a5a';
    ctx.lineWidth = 1;
    for (let i = 0; i <= displayWidth; i += 100) {
      ctx.beginPath();
      ctx.moveTo(i, 0);
      ctx.lineTo(i, height);
      ctx.stroke();
    }
    for (let i = 0; i <= height; i += 100) {
      ctx.beginPath();
      ctx.moveTo(0, i);
      ctx.lineTo(displayWidth, i);
      ctx.stroke();
    }

    // Draw debug info in top left
    if (debugInfo) {
      ctx.fillStyle = 'rgba(255, 255, 255, 0.1)';
      ctx.fillRect(10, 10, 200, 80);
      ctx.fillStyle = '#E0E0E0';
      ctx.font = 'bold 14px Arial';
      ctx.textAlign = 'left';
      ctx.fillText(`Angle: ${debugInfo.angle.toFixed(2)}°`, 20, 30);
      ctx.fillText(`Power: ${debugInfo.power}`, 20, 50);
      ctx.fillText(`Can Shoot: ${debugInfo.canShoot ? '✓' : '✗'}`, 20, 70);
    }

    // Scale floor points to fit new width
    const scaleX = displayWidth / (floor[floor.length - 1]?.x || displayWidth);

    // Fill area under floor with adjusted burgundy
    ctx.fillStyle = '#6B4C7A';
    ctx.beginPath();
    floor.forEach((point, idx) => {
      const x = point.x * scaleX;
      const y = height - (point.y / MAX_Y) * height;
      if (idx === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    });
    // Line down to bottom
    ctx.lineTo(floor[floor.length - 1].x * scaleX, height);
    ctx.lineTo(floor[0].x * scaleX, height);
    ctx.closePath();
    ctx.fill();

    // Draw floor line
    ctx.strokeStyle = '#BB88DD';
    ctx.lineWidth = 3;
    ctx.beginPath();
    floor.forEach((point, idx) => {
      const x = point.x * scaleX;
      const y = height - (point.y / MAX_Y) * height;
      if (idx === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    });
    ctx.stroke();

    // Draw floor points
    ctx.fillStyle = '#DD88FF';
    floor.forEach((point) => {
      const x = point.x * scaleX;
      const y = height - (point.y / MAX_Y) * height;
      ctx.beginPath();
      ctx.arc(x, y, 4, 0, Math.PI * 2);
      ctx.fill();
    });

    // Draw bullets
    ctx.fillStyle = '#FF0000';
    bullets.forEach((bullet) => {
      const x = bullet.pos.x * scaleX;
      const y = height - (bullet.pos.y / MAX_Y) * height;
      ctx.beginPath();
      ctx.arc(x, y, 3, 0, Math.PI * 2);
      ctx.fill();
    });

    // Extract floor x and y arrays for height interpolation
    const floorX = floor.map(p => p.x);
    const floorY = floor.map(p => p.y);

    // Draw players
    players.forEach((player) => {
      // Get exact height at player's x position using interpolation
      const playerFloorHeight = getHeightAt(floorX, floorY, player.pos);
      // Scale the height to absolute canvas position
      const playerHeightOnFloor = height - (playerFloorHeight / MAX_Y) * height;
      
      const x = player.pos * scaleX;
      const y = playerHeightOnFloor;
      
      // Draw player circle
      ctx.fillStyle = '#00DD88';
      ctx.beginPath();
      ctx.arc(x, y, 8, 0, Math.PI * 2);
      ctx.fill();
      
      // Draw player angle indicator
      ctx.strokeStyle = '#00FF99';
      ctx.lineWidth = 2;
      const angleRad = (player.angle * Math.PI) / 180;
      ctx.beginPath();
      ctx.moveTo(x, y);
      ctx.lineTo(x + Math.cos(angleRad) * 12, y - Math.sin(angleRad) * 12);
      ctx.stroke();
      
      // Draw username label
      ctx.fillStyle = '#E0E0E0';
      ctx.font = '12px Arial';
      ctx.textAlign = 'center';
      ctx.fillText(player.username, x, y - 15);
      
      // Draw points label
      ctx.font = '10px Arial';
      ctx.fillText(`Points: ${(player.points || 0).toFixed(1)}`, x, y - 3);
      
      // Draw shoot timeout label
      ctx.fillStyle = player.shoot_timeout === 0 ? '#00FF88' : '#FF9900';
      ctx.font = '10px Arial';
      ctx.fillText(`Timeout: ${player.shoot_timeout}`, x, y + 8);
    });
  }, [floor, players, bullets, displayWidth, height, debugInfo]);

  return (
    <div style={{ marginTop: '20px' }}>
      <canvas
        ref={canvasRef}
        width={displayWidth}
        height={height}
        style={{
          border: '2px solid #333',
          borderRadius: '4px',
          display: 'block',
          maxWidth: '100%',
        }}
      />
    </div>
  );
};
