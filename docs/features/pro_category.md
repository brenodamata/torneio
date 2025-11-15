# Pro (Double Elimination) Category

## Bracket Structure
- 8 teams seeded into double elimination bracket
- Winners bracket: all teams start in WB, advance with each win
- Losers bracket: first-round losers move to LB, as do losers of future WB rounds
- Rematches possible in finals if LB winner faces WB undefeated team

## Flow & Progression
- Matches proceed in round-robin order per double elimination standard (14 total games)
1. WB Quarterfinals (4 games)
2. WB Semifinals (2 games) + First LB round (2 WB QF losers cross)
3. WB Final (1 game), LB continues (next 2 games)
4. LB continues until only one team remains in LB
5. Grand Final: WB winner (undefeated) vs LB winner

## Seeding
- Can be random or use admin-configurable ranking
- Seeded so top seed faces bottom seed in QFs if not randomized

## Data Model Requirements
- `Bracket`: id, category_id, structure (JSON), round/state info (must track WB/LB)
- `BracketMatch`: id, bracket_id, round, match_number, team_1, team_2, wb/lb, winner/loser link

## Admin Controls
- Manually advance/edit any team/match/score (with full log)
- Reseed/reset bracket at any time pre-tournament; after start, requires full confirmation
- Force LB->WB finals reset if any inconsistency
- Lock bracket to prevent after-the-fact changes

## Edge Cases & Rules
- Forfeit: losing team automatically advanced to LB or eliminated if already in LB
- Incomplete round: warnings, bracket freeze until resolved by admin
- Rematch scenario: Grand Final may repeat, system must support back-to-back final games

## Open Questions
- Is there a need for bronze match (3rd place playoff)? Yes
- Can match order be reconfigured or only in strict double-elim sequence? Yes, match order can be reconfigured.
