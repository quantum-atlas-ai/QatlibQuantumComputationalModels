module

/-
Copyright (c) 2026 Qatlib Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

public import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith

/-!
# The four-cycle and the distance convention in Theorem 12

Adamczak et al., arXiv:0708.2096v1, pp. 4 and 10–11.
The vertices in cyclic order are 00, 01, 11, 10. Work with exact rationals
after applying the paper's spectral averaging identity (8). The zero
eigenspace is kept together before taking squares, as required by (8).
-/

@[expose] public section

namespace QatlibQuantumComputationalModels.Papers.CycleMix07.MainResults

/-- Four-cycle adjacency, with each edge toggling one bit. -/
def adjacency (v : Bool → Bool → ℚ) (a b : Bool) : ℚ := v (!a) b + v a (!b)

/-- Projection of the initial vertex onto the constant eigenvector. -/
def plusPart (_ _ : Bool) : ℚ := 1 / 4

/-- Projection onto the alternating eigenvector. -/
def minusPart (a b : Bool) : ℚ := if a == b then 1 / 4 else -(1 / 4)

/-- Projection onto the zero eigenspace, including both degenerate modes. -/
def zeroPart (a b : Bool) : ℚ := if a == b then (if a then -(1 / 2) else 1 / 2) else 0

/-- The three components sum to the initial unit mass at 00. -/
theorem initial_split (a b : Bool) :
    plusPart a b + zeroPart a b + minusPart a b =
      (if a || b then 0 else 1) := by
  cases a <;> cases b <;> norm_num [plusPart, minusPart, zeroPart]

/-- These are eigencomponents for the three distinct eigenvalues 2, 0 and −2. -/
theorem eigencomponents (a b : Bool) :
    adjacency plusPart a b = 2 * plusPart a b ∧
    adjacency zeroPart a b = 0 ∧
    adjacency minusPart a b = -2 * minusPart a b := by
  cases a <;> cases b <;> norm_num [adjacency, plusPart, minusPart, zeroPart]

/-- The diagonal-by-eigenvalue sum of Eq. (8) for this initial state. -/
def spectralAverage (a b : Bool) : ℚ :=
  (plusPart a b)^2 + (zeroPart a b)^2 + (minusPart a b)^2

/-- The average probabilities alternate between 3/8 and 1/8. -/
theorem average_entries (a b : Bool) :
    spectralAverage a b = if a == b then 3 / 8 else 1 / 8 := by
  cases a <;> cases b <;> norm_num [spectralAverage, plusPart, minusPart, zeroPart]

/-- Sum of absolute deviations from uniform as defined on p. 4. -/
def distance (p : Bool → Bool → ℚ) : ℚ :=
  |p false false - 1 / 4| + |p false true - 1 / 4| +
    |p true true - 1 / 4| + |p true false - 1 / 4|

/-- The average has exact unhalved distance 1/2. -/
theorem four_cycle_distance : distance spectralAverage = 1 / 2 := by
  norm_num [distance, average_entries]

/-- The printed Theorem 12 bound fails for the paper's unhalved convention. -/
theorem exceeds_printed_bound : 1 / 4 < distance spectralAverage := by
  rw [four_cycle_distance]
  norm_num

/-- The conventional half-distance meets the threshold exactly in this example. -/
theorem half_distance_at_threshold : distance spectralAverage / 2 = 1 / 4 := by
  rw [four_cycle_distance]
  norm_num

/-- Conditional size estimate for a two-level mean distribution. If there are
k exceptional vertices of deviation (n-k)/n² and the remaining n-k have
deviation k/n², with at most two exceptions, the unhalved distance is O(1/n).
Deriving this spectral pattern for every cycle is a separate obligation. -/
theorem family_distance_bound (n k : ℚ) (hn : 0 < n) (hk : k ≤ 2) :
    (k * (n - k) + (n - k) * k) / n^2 ≤ 4 / n := by
  rw [div_le_div_iff₀ (sq_pos_of_pos hn) hn]
  nlinarith [mul_le_mul_of_nonneg_right hk (sq_nonneg n), mul_nonneg (sq_nonneg k) hn.le]

end QatlibQuantumComputationalModels.Papers.CycleMix07.MainResults
