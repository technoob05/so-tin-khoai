import Std

namespace TSV

-- Abstract the three ASCII delimiters that the shell wrapper replaces with
-- spaces in transcripts, and rejects in fixture keys. The wrapper's timestamp
-- removal and space collapsing preserve delimiter-freedom; tests exercise it.
def clean (c : Char) : Char :=
  if c == '\t' || c == '\n' || c == '\r' then ' ' else c

def field (xs : List Char) : List Char := xs.map clean

theorem clean_no_tab (c : Char) : clean c ≠ '\t' := by
  unfold clean
  split <;> simp_all

theorem clean_no_lf (c : Char) : clean c ≠ '\n' := by
  unfold clean
  split <;> simp_all

theorem clean_no_cr (c : Char) : clean c ≠ '\r' := by
  unfold clean
  split <;> simp_all

theorem field_no_tab (xs : List Char) : '\t' ∉ field xs := by
  simp [field, List.mem_map]
  exact fun c _ h => clean_no_tab c h

theorem field_no_lf (xs : List Char) : '\n' ∉ field xs := by
  simp [field, List.mem_map]
  exact fun c _ h => clean_no_lf c h

theorem field_no_cr (xs : List Char) : '\r' ∉ field xs := by
  simp [field, List.mem_map]
  exact fun c _ h => clean_no_cr c h

-- A raw fixture key satisfying the validation predicate is not changed by
-- the abstract cleaning function, so distinct valid keys remain distinct.
theorem valid_key_unchanged (xs : List Char)
    (ht : '\t' ∉ xs) (hn : '\n' ∉ xs) (hr : '\r' ∉ xs) : field xs = xs := by
  induction xs with
  | nil => rfl
  | cons c rest ih =>
    simp only [List.mem_cons, not_or] at ht hn hr
    change clean c :: field rest = c :: rest
    have hc : clean c = c := by
      simp [clean, Ne.symm ht.1, Ne.symm hn.1, Ne.symm hr.1]
    rw [hc, ih ht.2 hn.2 hr.2]

def row (a b c d : List Char) : List Char :=
  field a ++ ['\t'] ++ field b ++ ['\t'] ++ field c ++ ['\t'] ++ field d ++ ['\n']

theorem count_field (xs : List Char) (ch : Char) (h : ch ∉ field xs) :
    (field xs).count ch = 0 := by
  exact List.count_eq_zero.mpr h

theorem row_three_tabs (a b c d : List Char) : (row a b c d).count '\t' = 3 := by
  simp [row, List.count_append, count_field _ _ (field_no_tab _)]

theorem row_one_lf (a b c d : List Char) : (row a b c d).count '\n' = 1 := by
  simp [row, List.count_append, count_field _ _ (field_no_lf _)]

theorem row_no_cr (a b c d : List Char) : (row a b c d).count '\r' = 0 := by
  simp [row, List.count_append, count_field _ _ (field_no_cr _)]

#print axioms valid_key_unchanged
#print axioms row_three_tabs
#print axioms row_one_lf
#print axioms row_no_cr

end TSV
