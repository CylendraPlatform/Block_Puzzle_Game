#!/usr/bin/env python3
"""Reproducible PT-03 Economy Simulation (fixed seeds, configurable parameters).

Covers:
- Failed & abandoned attempts
- Repeated purchases & multiple hints in one level (OI-3 2-star cap)
- Booster consumption (Extra Time, Freeze Timer)
- Improved stars (delta-only reward) vs replay farming (0 duplicate credit)
- Zero starting balance & repeated insufficient-funds attempts
- Chapter completion rewards (50 coins once per chapter)
- Different difficulty curves (easy, balanced, hard, spike)
"""

from __future__ import annotations

import argparse
import json
import random
from dataclasses import dataclass, field
from typing import Dict, List


ECONOMY_CONFIG = {
    "economy_version": "1.0.0",
    "starting_balance": 100,
    "first_clear_reward": 10,
    "second_star_bonus": 5,
    "third_star_bonus": 10,
    "chapter_completion_reward": 50,
    "hint_cost": 30,
    "booster_cost": 50,
    "undo_cost": 0,
}


def stars_to_cumulative_reward(stars: int, cfg: Dict) -> int:
    if stars <= 0:
        return 0
    total = cfg["first_clear_reward"]
    if stars >= 2:
        total += cfg["second_star_bonus"]
    if stars >= 3:
        total += cfg["third_star_bonus"]
    return total


@dataclass
class SimWallet:
    balance: int
    rewarded_stars: Dict[str, int] = field(default_factory=dict)
    chapter_rewarded: Dict[str, bool] = field(default_factory=dict)
    boosters: Dict[str, int] = field(default_factory=lambda: {"extra_time": 0, "freeze_timer": 0})
    insufficient_funds_rejections: int = 0
    duplicate_replay_credits: int = 0
    total_earned: int = 0
    total_spent: int = 0
    hints_used: int = 0
    boosters_bought: int = 0
    boosters_consumed: int = 0

    def try_spend(self, amount: int) -> bool:
        if amount < 0 or self.balance < amount:
            self.insufficient_funds_rejections += 1
            return False
        self.balance -= amount
        self.total_spent += amount
        return True

    def credit_level(self, level_id: str, earned_stars: int, cfg: Dict) -> int:
        prev = self.rewarded_stars.get(level_id, 0)
        if earned_stars <= prev:
            return 0
        delta = stars_to_cumulative_reward(earned_stars, cfg) - stars_to_cumulative_reward(prev, cfg)
        self.rewarded_stars[level_id] = earned_stars
        self.balance += delta
        self.total_earned += delta
        return delta

    def credit_chapter(self, chapter_id: str, cfg: Dict) -> int:
        if self.chapter_rewarded.get(chapter_id, False):
            return 0
        self.chapter_rewarded[chapter_id] = True
        amt = cfg["chapter_completion_reward"]
        self.balance += amt
        self.total_earned += amt
        return amt


def simulate_curve(curve_name: str, seed: int, starting_balance: int, cfg: Dict) -> Dict:
    rng = random.Random(seed)
    w = SimWallet(balance=starting_balance)
    chapters = [("ch1", 10), ("ch2", 10), ("ch3", 10)]

    fail_prob_base = {"easy": 0.08, "balanced": 0.22, "hard": 0.40, "spike": 0.30}[curve_name]

    for ch_idx, (ch_id, count) in enumerate(chapters):
        for lv in range(1, count + 1):
            lid = f"{ch_id}_{lv:02d}"
            fail_p = fail_prob_base + (0.25 if curve_name == "spike" and lv in (5, 9, 10) else 0.0)
            cleared = False
            attempts = 0
            while not cleared and attempts < 6:
                attempts += 1
                used_hint = False
                if rng.random() < fail_p:
                    # Failed or abandoned attempt: maybe bought a booster or hint first
                    if rng.random() < 0.35 and w.try_spend(cfg["hint_cost"]):
                        w.hints_used += 1
                    if rng.random() < 0.25 and w.try_spend(cfg["booster_cost"]):
                        w.boosters_bought += 1
                        w.boosters_consumed += 1
                    continue
                # Player might use multiple hints on harder levels
                hint_rolls = 2 if (curve_name in ("hard", "spike") and rng.random() < 0.2) else (1 if rng.random() < 0.25 else 0)
                for _ in range(hint_rolls):
                    if w.try_spend(cfg["hint_cost"]):
                        w.hints_used += 1
                        used_hint = True
                if rng.random() < 0.20 and w.try_spend(cfg["booster_cost"]):
                    w.boosters_bought += 1
                    w.boosters_consumed += 1
                stars = rng.choices([1, 2, 3], weights=[0.2, 0.35, 0.45])[0]
                if used_hint:
                    stars = min(stars, 2)  # OI-3 2-star cap
                w.credit_level(lid, stars, cfg)
                cleared = True

            # Replay attempt: sometimes improves stars, sometimes farms same/worse
            if rng.random() < 0.35:
                prev_stars = w.rewarded_stars.get(lid, 0)
                replay_stars = rng.choices([1, 2, 3], weights=[0.15, 0.35, 0.50])[0]
                earned = w.credit_level(lid, replay_stars, cfg)
                assert earned >= 0
                if replay_stars <= prev_stars and earned > 0:
                    w.duplicate_replay_credits += 1

        w.credit_chapter(ch_id, cfg)
        # Re-checking chapter completion must not double credit
        assert w.credit_chapter(ch_id, cfg) == 0

    return {
        "curve": curve_name,
        "seed": seed,
        "starting_balance": starting_balance,
        "ending_balance": w.balance,
        "total_earned": w.total_earned,
        "total_spent": w.total_spent,
        "hints_used": w.hints_used,
        "boosters_bought": w.boosters_bought,
        "boosters_consumed": w.boosters_consumed,
        "insufficient_funds_rejections": w.insufficient_funds_rejections,
        "duplicate_replay_credits": w.duplicate_replay_credits,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="PT-03 Reproducible Economy Simulation")
    parser.add_argument("--seed", type=int, default=20261215)
    args = parser.parse_args()

    results: List[Dict] = []
    for idx, curve in enumerate(["easy", "balanced", "hard", "spike"]):
        results.append(simulate_curve(curve, args.seed + idx, ECONOMY_CONFIG["starting_balance"], ECONOMY_CONFIG))
    results.append(simulate_curve("balanced", args.seed + 99, 0, ECONOMY_CONFIG))

    # Deterministic insufficient-funds stress check
    zero_w = SimWallet(balance=0)
    for _ in range(10):
        assert not zero_w.try_spend(ECONOMY_CONFIG["hint_cost"])
        assert not zero_w.try_spend(ECONOMY_CONFIG["booster_cost"])
    assert zero_w.balance == 0
    assert zero_w.insufficient_funds_rejections == 20

    print(json.dumps({"config": ECONOMY_CONFIG, "runs": results, "zero_balance_stress_ok": True}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
