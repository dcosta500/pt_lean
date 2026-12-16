import Law.Common

/-!
# DL 16/2017, art. 62 — entry into force and effective dates

Articles formalized: DL 16/2017 [decreto] art. 62 n.os 1–3.

Modelling choices:
* Publication date 2017-02-01 (Diário da República n.º 23/2017, Série I, as shown in the DB heading).
  "entra em vigor 10 dias após a data da sua publicação" is read as publication date + 10 calendar
  days, i.e. 2017-02-11 (the day of publication is not counted).
* n.º 2: the new companies are constituted, and the scission of the system is effective, on the
  entry-into-force date, "sem prejuízo" of art. 4 n.º 2 and art. 32 n.º 2, which report the
  accounting and tax effects of the scission to 2017-01-01. Those two carve-outs are encoded locally
  (read from the DB) and cited on their own definition.
* n.º 3: for users of Águas do Norte, S. A. falling within the new systems, the regime of the
  decree-law and concession contracts (notably tariffs and CTA, the latter "quando aplicável")
  applies from 2017-01-01, without prejudice to the duty to pay the tariffs fixed under art. 3 of
  DL 72/2016. Whether a user falls within the new systems and whether CTA applies are inputs.

Notes (not findings):
* The retroactive window 2017-01-01 .. 2017-02-10 (41 days) is intended: operations by Águas do Norte
  in that window are attributed, for accounting/tax purposes only, to companies that legally exist
  only from 2017-02-11 (`retroactive_window_length`, `accounting_precedes_constitution`).
* The DB `vigor` of the fragment is the placeholder 1900-01-01.

Left out: the content of the DL 72/2016 tariff dispatch (outside the text).
-/

namespace Law.Acts.DL_16_2017.P014

/-- Publication date of DL 16/2017 (DR n.º 23/2017, Série I, 2017-02-01), from the DB heading. -/
def publicationDate : Date := ⟨2017, 2, 1⟩

/-- Source: DL 16/2017 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Entry into force: 10 days after publication. -/
def entryIntoForce : Date := publicationDate.addDays 10

/-- Source: DL 16/2017 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Accounting/tax effects of the Águas do Douro e Paiva scission reported to 2017-01-01. -/
def accountingReportDate_ADP : Date := ⟨2017, 1, 1⟩

/-- Source: DL 16/2017 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Accounting/tax effects of the SIMDOURO scission reported to 2017-01-01. -/
def accountingReportDate_SIMDOURO : Date := ⟨2017, 1, 1⟩

/-- The two companies created by scission whose effects art. 62 n.º 2 carves out. -/
inductive NewCompany | aguasDouroPaiva | simdouro
  deriving DecidableEq, Repr

/-- Which legal effect of the restructuring is being dated. -/
inductive Effect
  | constitution        -- the company is legally constituted
  | scissionCivil       -- the scission of the system is effective (general rule)
  | scissionAccounting  -- accounting and tax effects of the scission
  deriving DecidableEq, Repr

/-- Source: DL 16/2017 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Date from which each effect holds: constitution and scission on entry into force, save the accounting/tax effects reported back by arts. 4 n.º 2 and 32 n.º 2. -/
def effectDate (c : NewCompany) : Effect → Date
  | .constitution => entryIntoForce
  | .scissionCivil => entryIntoForce
  | .scissionAccounting =>
      match c with
      | .aguasDouroPaiva => accountingReportDate_ADP
      | .simdouro => accountingReportDate_SIMDOURO

/-- Whether an effect holds on day `d`. -/
def effectHolds (c : NewCompany) (e : Effect) (d : Date) : Bool := decide (effectDate c e ≤ d)

/-- Start of the retroactive tariff/CTA regime of n.º 3. -/
def regimeStart : Date := ⟨2017, 1, 1⟩

/-- Source: DL 16/2017 [decreto] art. 62 n.º 3 (vigor 1900-01-01). For an Águas do Norte user within the new systems, the DL/concession regime (tariffs; CTA when applicable) governs day `d` from 2017-01-01. -/
def newRegimeApplies (userInNewSystem : Bool) (d : Date) : Bool :=
  userInNewSystem && decide (regimeStart ≤ d)

/-- Source: DL 16/2017 [decreto] art. 62 n.º 3 (vigor 1900-01-01). CTA follows the new regime only "quando aplicável". -/
def ctaUnderNewRegime (userInNewSystem ctaApplicable : Bool) (d : Date) : Bool :=
  newRegimeApplies userInNewSystem d && ctaApplicable

/-- Source: DL 16/2017 [decreto] art. 62 n.º 3 (vigor 1900-01-01). The duty to pay the tariffs fixed under DL 72/2016 art. 3 is preserved ("sem prejuízo") whatever regime applies. -/
def dl72TariffDutyPreserved (_userInNewSystem : Bool) (_d : Date) : Bool := true

theorem entryIntoForce_date : entryIntoForce = ⟨2017, 2, 11⟩ := by decide +kernel

/-- The retroactive window (regime start up to the day before entry into force) has 41 days. -/
theorem retroactive_window_length :
    entryIntoForce.toDays - regimeStart.toDays = 41 := by decide +kernel

/-- For both companies, accounting effects precede legal constitution. -/
theorem accounting_precedes_constitution (c : NewCompany) :
    effectDate c .scissionAccounting < effectDate c .constitution := by
  cases c <;> decide

/-- In the window, the new tariff regime and accounting attribution apply although the company
    does not yet exist. -/
theorem window_gap (c : NewCompany) (d : Date)
    (h1 : regimeStart ≤ d) (h2 : d < entryIntoForce) :
    newRegimeApplies true d = true ∧ effectHolds c .scissionAccounting d = true ∧
      effectHolds c .constitution d = false := by
  have e : effectDate c .scissionAccounting = regimeStart := by cases c <;> rfl
  refine ⟨?_, ?_, ?_⟩
  · show (true && decide (regimeStart ≤ d)) = true
    simp only [Bool.true_and]; exact decide_eq_true h1
  · show decide (effectDate c .scissionAccounting ≤ d) = true
    rw [e]; exact decide_eq_true h1
  · show decide (entryIntoForce ≤ d) = false
    exact decide_eq_false (fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 h))

end Law.Acts.DL_16_2017.P014
