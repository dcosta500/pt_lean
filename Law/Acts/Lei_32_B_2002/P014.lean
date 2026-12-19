import Law.Common

/-!
# Lei 32-B/2002 (State Budget for 2003), arts. 63, 64, 69 — public debt and leasing ceilings

Articles formalized:
* art. 63 — foreign-currency exposure of the State's direct public debt capped at 10 % of the total
  direct debt "em cada momento"; exposure = financial liabilities (derivatives tied to loan contracts
  included) whose currency risk is not hedged (n.º 2).
* art. 64 — floating debt: outstanding live issues capped at 8 000 000 000 € at every moment,
  "sem prejuízo do disposto no n.º 2 do artigo 66.º".
* art. 69 n.º 1 — payments on public investment contracts in leasing form capped at 43 454 275 €.

Modelling choices and readings:
* Money in cents, rate in milli-percent (`Law.Common`). The 10 % test is done exactly:
  `exposure * 100000 ≤ total * 10000`, no rounding.
* Art. 63: each liability carries its amount, whether it is denominated in euro, and whether its
  currency risk is hedged. Only non-euro, unhedged liabilities count. Whether a given hedge "covers"
  the risk is a judgment input (`hedged : Bool`).
* Art. 64 vs art. 66 n.º 2: art. 66 n.º 2 (read from the DB) separately authorises floating debt for
  repo operations with Obrigações do Tesouro, with a balance capped at 1 500 000 000 €. We read
  "sem prejuízo" as making the two ceilings independent (repo floating debt not counted against the
  8 000 000 000 € ceiling) and also encode the alternative single-pool reading; theorem
  `readings_differ` gives the exact case where they diverge (combined stock above 8 000 000 000 €,
  up to 9 500 000 000 €). This is an interpretive note, not a finding: "sem prejuízo" plainly
  preserves the art. 66 authority.
* The articles do not themselves name a year; the Budget law is for 2003, but no triage as
  `superseded` since the text does not limit them to a year.

Left out:
* art. 69 n.º 2 (authorisation to make budget changes following the revision of the Lei de
  Programação Militar): no decidable condition. The reference in n.º 1 to art. 12 n.º 1 of Lei
  Orgânica 5/2001 is only cited, not encoded.

Findings: none.
-/

namespace Law.Acts.Lei_32_B_2002.P014

open Law

/-! ## Art. 63 — foreign-currency exposure -/

/-- A financial liability of the State's direct debt (loan or associated derivative). -/
structure Liability where
  amount : Cents
  inEuro : Bool
  /-- judgment input: currency risk is covered ("cujo risco cambial não se encontre coberto") -/
  hedged : Bool
  deriving Repr

/-- Source: Lei 32-B/2002 [decreto] art. 63 n.º 2 (vigor 1900-01-01). A liability counts towards currency exposure iff it is in a currency other than the euro and unhedged. -/
def counts (l : Liability) : Bool := !l.inEuro && !l.hedged

/-- Source: Lei 32-B/2002 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Currency exposure: sum of non-euro liabilities (derivatives included) whose currency risk is not hedged. -/
def exposure : List Liability → Cents
  | [] => 0
  | l :: ls => (if counts l then l.amount else 0) + exposure ls

/-- Source: Lei 32-B/2002 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Ceiling: 10 % (10000 milli-percent) of total direct public debt. -/
def exposureCap : Rate := 10000

/-- Source: Lei 32-B/2002 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Compliance at a given moment: exposure ≤ 10 % of total direct debt (exact). -/
def art63Compliant (ls : List Liability) (totalDirectDebt : Cents) : Prop :=
  exposure ls * 100000 ≤ totalDirectDebt * exposureCap

instance (ls : List Liability) (t : Cents) : Decidable (art63Compliant ls t) := by
  unfold art63Compliant; infer_instance

/-- A portfolio fully in euro has zero exposure. -/
theorem exposure_allEuro (ls : List Liability) (h : ∀ l ∈ ls, l.inEuro = true) :
    exposure ls = 0 := by
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    simp only [exposure, counts, h l (List.mem_cons_self ..), Bool.not_true, Bool.false_and]
    simp [ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

/-- Hedging the currency risk of one more liability (amount ≥ 0) never increases exposure. -/
theorem hedging_reduces (l : Liability) (ls : List Liability) (h : 0 ≤ l.amount) :
    exposure ({ l with hedged := true } :: ls) ≤ exposure (l :: ls) := by
  simp only [exposure, counts, Bool.not_true, Bool.and_false]
  have h0 : (if false = true then l.amount else 0) = 0 := rfl
  rw [h0]
  split <;> unfold Cents at * <;> omega

/-- Compliance is monotone in the total direct debt: borrowing more in euro never breaches art. 63. -/
theorem compliant_mono (ls : List Liability) (t t' : Cents) (ht : t ≤ t')
    (h : art63Compliant ls t) : art63Compliant ls t' := by
  unfold art63Compliant exposureCap at *; unfold Cents Rate at *; omega

/-- Adding an unhedged foreign-currency loan of amount `a` to both exposure and total: the
    exposure ratio may be breached even when it was compliant before (cap is a share, not an amount). -/
example : art63Compliant [⟨10, false, false⟩] 100 ∧
    ¬ art63Compliant [⟨10, false, false⟩, ⟨5, false, false⟩] 105 := by decide

/-! ## Art. 64 and art. 66 n.º 2 — floating debt -/

/-- Source: Lei 32-B/2002 [decreto] art. 64 (vigor 1900-01-01). Ceiling on outstanding live floating-debt issues at every moment: 8 000 000 000 €. -/
def floatingCap : Cents := 800000000000

/-- Source: Lei 32-B/2002 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Ceiling on the balance of floating debt issued for repo operations with Obrigações do Tesouro: 1 500 000 000 €. -/
def repoFloatingCap : Cents := 150000000000

/-- Source: Lei 32-B/2002 [decreto] art. 64 (vigor 1900-01-01). Adopted reading: art. 64 floating debt and art. 66 n.º 2 repo floating debt have independent ceilings ("sem prejuízo"). -/
def floatingCompliant (general repo : Cents) : Prop :=
  general ≤ floatingCap ∧ repo ≤ repoFloatingCap

/-- Alternative reading: repo floating debt also counts against the art. 64 ceiling. -/
def floatingCompliantPooled (general repo : Cents) : Prop :=
  general + repo ≤ floatingCap ∧ repo ≤ repoFloatingCap

/-- Under the independent reading the combined floating-debt stock may reach 9 500 000 000 €. -/
theorem independent_max (g r : Cents) (h : floatingCompliant g r) :
    g + r ≤ 950000000000 := by
  unfold floatingCompliant floatingCap repoFloatingCap at h; unfold Cents at *; omega

/-- The pooled reading is stricter: anything compliant under it is compliant under the independent
    reading (for nonnegative repo stock). `readings_diverge_case` shows the converse fails. -/
theorem pooled_stricter (g r : Cents) :
    floatingCompliantPooled g r → floatingCompliant g r ∨ r < 0 := by
  unfold floatingCompliantPooled floatingCompliant floatingCap repoFloatingCap
  unfold Cents at *; omega

theorem readings_diverge_case :
    floatingCompliant 800000000000 150000000000 ∧
    ¬ floatingCompliantPooled 800000000000 150000000000 := by
  unfold floatingCompliant floatingCompliantPooled floatingCap repoFloatingCap; decide

/-! ## Art. 69 n.º 1 — leasing payments -/

/-- Source: Lei 32-B/2002 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Ceiling on payments under public investment contracts in leasing form: 43 454 275 €. -/
def leasingCap : Cents := 4345427500

/-- Source: Lei 32-B/2002 [decreto] art. 69 n.º 1 (vigor 1900-01-01). The Government is authorised to pay the leasing instalments iff their total does not exceed the ceiling. -/
def leasingAuthorised (instalments : List Cents) : Prop :=
  instalments.foldr (· + ·) 0 ≤ leasingCap

instance (xs : List Cents) : Decidable (leasingAuthorised xs) := by
  unfold leasingAuthorised; infer_instance

end Law.Acts.Lei_32_B_2002.P014
