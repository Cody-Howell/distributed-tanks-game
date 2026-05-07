import { useEffect, useState } from "react";
import "../App.css";
import { LobbiesDebug } from "../components/LobbiesDebug";
import { GameTest } from "../components/GameTest";
import { useAdmin } from "../hooks/useAdmin";
import { Link } from "react-router-dom";

const Nav = () => ( 
  <nav className="nav-primary" style={{ marginBottom: '20px' }}>
    <Link to="/" style={{ marginRight: '20px' }}>Home</Link>
    <Link to="/admin">Admin</Link>
  </nav>
);

const sectionStyle = {
  border: "1px solid var(--burgundy-200)",
  padding: "15px",
  marginBottom: "20px",
  borderRadius: "5px",
  backgroundColor: "var(--burgundy-50)",
};

const sectionHeaderStyle = {
  marginTop: 0,
  color: "var(--burgundy-600)",
  fontSize: "16px",
};

export default function Admin() {
  const { adminStatus, loading, error, socketConnected, refetch } = useAdmin();
  const [lastUpdated, setLastUpdated] = useState<Date | null>(null);

  useEffect(() => {
    if (adminStatus) {
      setLastUpdated(new Date());
    }
  }, [adminStatus]);

  if (loading && !socketConnected) {
    return (
      <div style={{ padding: "20px" }}>
        <Nav />
        <h1 style={{ color: "var(--burgundy-600)" }}>Connecting to WebSocket...</h1>
        <p style={{ color: "var(--burgundy-500)" }}>Attempting to establish connection to backend...</p>
        <div style={{ 
          marginTop: "20px", 
          padding: "10px", 
          backgroundColor: "var(--burgundy-100)", 
          border: "1px solid var(--burgundy-200)", 
          borderRadius: "4px",
          color: "var(--burgundy-600)"
        }}>
          <p>If this takes too long, try refreshing the page.</p>
        </div>
      </div>
    );
  }

  if (!socketConnected) {
    return (
      <div style={{ padding: "20px" }}>
        <Nav />
        <h1 style={{ color: "var(--burgundy-600)" }}>WebSocket Disconnected</h1>
        <p style={{ color: "var(--burgundy-500)" }}>Unable to connect to the backend WebSocket.</p>
        <div style={{ 
          marginTop: "20px", 
          padding: "10px", 
          backgroundColor: "var(--burgundy-50)", 
          border: "1px solid var(--burgundy-200)", 
          borderRadius: "4px", 
          color: "var(--burgundy-600)" 
        }}>
          <p><strong>Troubleshooting:</strong></p>
          <ul>
            <li>Check that the backend is running on port 4000</li>
            <li>Check browser console for detailed error messages</li>
            <li>Try refreshing the page</li>
          </ul>
        </div>
        <button
          onClick={refetch}
          className="btn-primary"
          style={{ marginTop: "10px" }}
        >
          Retry
        </button>
      </div>
    );
  }

  return (
    <div style={{ padding: "20px", maxWidth: "900px", margin: "0 auto" }}>
      <Nav />
      <h1 style={{ color: "var(--burgundy-600)" }}>Cluster Administration</h1>

      {error && (
        <div style={{ 
          padding: "10px", 
          backgroundColor: "var(--burgundy-100)", 
          border: "1px solid var(--burgundy-200)", 
          borderRadius: "4px", 
          color: "var(--burgundy-600)", 
          marginBottom: "20px" 
        }}>
          <strong>Error:</strong> {error}
        </div>
      )}

      {/* Current Node Info */}
      <section style={{ ...sectionStyle, opacity: adminStatus ? 1 : 0.5 }}>
        <h2 style={sectionHeaderStyle}>Current Node</h2>
        {adminStatus ? (
          <p style={{ fontSize: "18px", margin: "8px 0", color: "var(--burgundy-600)" }}>
            <strong>Node Name:</strong> {adminStatus.cluster_status.current_node}
          </p>
        ) : (
          <p style={{ color: "var(--burgundy-400)" }}>Loading...</p>
        )}
      </section>

      {/* WebSocket Connection Status */}
      <section style={sectionStyle}>
        <h2 style={sectionHeaderStyle}>WebSocket Connection</h2>
        <div style={{ display: "flex", alignItems: "center", gap: "10px" }}>
          <div
            style={{
              width: "16px",
              height: "16px",
              borderRadius: "50%",
              backgroundColor: socketConnected ? "var(--burgundy-300)" : "#ddd",
              boxShadow: socketConnected
                ? "0 0 6px rgba(180, 131, 170, 0.6)"
                : "0 0 6px rgba(220, 220, 220, 0.8)",
            }}
          />
          <span style={{ fontSize: "16px", fontWeight: "500", color: "var(--burgundy-600)" }}>
            {socketConnected ? "Connected" : "Disconnected"}
          </span>
        </div>
      </section>

      {/* Connected Nodes */}
      <section style={sectionStyle}>
        <h2 style={sectionHeaderStyle}>Connected Nodes</h2>
        {adminStatus?.cluster_status.all_nodes && adminStatus.cluster_status.all_nodes.length > 0 ? (
          <ul style={{ margin: "10px 0", paddingLeft: "20px" }}>
            {adminStatus.cluster_status.all_nodes.map((node, idx) => (
              <li
                key={idx}
                style={{
                  padding: "8px",
                  margin: "5px 0",
                  color: "var(--burgundy-600)"
                }}
              >
                {node === adminStatus.cluster_status.current_node && "[CURRENT] "}
                {node}
              </li>
            ))}
          </ul>
        ) : (
          <p style={{ color: "var(--burgundy-400)" }}>No nodes connected</p>
        )}
      </section>

      {/* Game Test */}
      <section style={sectionStyle}>
        <h2 style={sectionHeaderStyle}>Game Test</h2>
        <GameTest />
      </section>

      {/* Lobbies Debug */}
      <section style={sectionStyle}>
        <h2 style={sectionHeaderStyle}>Lobbies Debug</h2>
        <LobbiesDebug />
      </section>

      {/* Last Updated */}
      <div style={{ fontSize: "12px", color: "var(--burgundy-600)", textAlign: "center" }}>
        Last updated: {lastUpdated?.toLocaleTimeString()}
        <br />
        <button
          onClick={refetch}
          className="btn-primary"
          style={{ marginTop: "10px" }}
        >
          Refresh Now
        </button>
      </div>
    </div>
  );
}
