Game Features:
- Multiple tanks can move on randomly generated terrain
    - Tanks have restrictions based on slope
- Tanks can fire to destroy terrain
- Tanks can fire to damage other players
- Tanks have multiple different bullet types which change the cooldown accordingly
    - Simple bullet, blows up once it hits something
    - Other bullet types to be determined

Distributed Features:
- Players can be initialized in the global player state
- Players can join an un-started game and wait for it to begin
    - If they leave early, they can come back and be back in the lobby they left from, keys are simple strings
- Games are run through channels to multiple backend nodes
    - Games can continue as long as at least 1 backend node is available

Other Features:
- Game history (scores, winner) are persisted to disk to be viewed
- Real-time leaderboard for in-game scores for each player
    - All players are listed even if they're out of the game
- Cosmetic changes to change tank color
    - Points have some divisor for actual currency in the shop
    - All-time leaderboard for total points (which _include_ points you've spent, which decreases your total)

Risky Features:
Everything in Resiliency (primarily the connections/Channels), not including data inconsistency between players. We just haven't done distributed failover setups or Elixir singletons across nodes, so... nervous about them. 



# Schedule

- April 4
[x]Scaffold the project (Frontend Backend)
[]Ship an empty app with CI/CD
[]Create README targeted towards future employers
[]*5 Deploy empty app to class server.
[]*20 Frontend and actor system have two way communication.

- April 11
[]implement half the game logic
[]support player movement
[]support player points
[]support game terrain

- April 18
[]*20 Server runs multiple lobbies
[]*20 Backend cluster can recover from a node going down
[]implement many bullet types

- April 25
[]*80 80+ tests implemented
[]*15 all proposed game rules implemented
[]*5 countdown before game starts
[]*10 other things section


# Game controls
left arrow toggle angle left
right arrow toggle angle right
up arrow toggle power up
down arrow toggle power down

A key move left
D key move right

# Bullets
Space bar general shot 
