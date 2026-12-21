import Law.Common

/-!
# Varios batch 2041 — DORA coimas (Lei 73/2025), IFOP pilot projects (Portaria 476/2001),
Douro vineyard classes (Portaria 413/2001), pensioners' medicines (Portaria 91/2006), SSMJ/ADM
extraordinary beneficiaries (Portarias 1402/2007, 1393/2007), Portaria 1031/2009, fleet
scrapping (Portaria 1398/2009), INOV-Export (Portaria 238/2010)

## Articles formalized (text read from `data/dre.sqlite3`)
* `Lei 73/2025 [corpo] art. 11`: the three coima frames a)/b)/c) by sector and by agent
  (`frame`, `sectorA/B/C`), and n.º 2 raising of the maximum (`raisedMaxScaled`).
* `Lei 73/2025 [corpo] art. 12`: publication of final convictions for grave / muito grave
  contraordenações and the five-year, non-indexable window (`mustPublish`, `onlineWindow`).
* `Portaria 476/2001 [anexo]` arts. 7, 9, 10, 11, 12, 13: eligible expense categories and the
  20 % cap on ATP transport (`transportCapR1/R2`), IFOP ≤ 75 % grant (`grantOk`), 15-day reply,
  2006-09-30 closing (`replyOnTime476`, `applicationOpen476`), 120-day decision with interruption
  (`decisionDeadline476`), 30-day protocol signature, payment conditions and 25 %/20 % first/last
  instalments (`instalmentsOk`), promoter obligations with deadlines (`startOnTime`,
  `alienationNeedsAuth`, `reportOnTime`).
* `Portaria 413/2001 [anexo]` arts. 4, 5: yearly deadlines (31 Jan, 15 May), 15-day reclamation
  without suspensive effect, and the classes A–I by score (`inClass`).
* `Portaria 91/2006 [decreto]` arts. 1, 2: income ≤ 14 × SMN condition and 31 March renewal
  deadlines (`eligible91`, `renewalOnTime`).
* `Portaria 1402/2007 [corpo] art. 2` and `Portaria 1393/2007 [corpo] art. 2` (identical texts,
  SSMJ and ADM): 3-month option windows, effect from day 1 of the month after acceptance,
  renunciation for those starting on/after 2006-01-01, transfer of family members
  (`OptionCase`, `optionDeadline`, `effectDate`, `mayRenounce`).
* `Portaria 1031/2009 [corpo] art. 4`: application from the 2012-2013 intake (`applies1031`).
* `Portaria 1398/2009 [anexo]` arts. 4, 7, 8, 10, 11: vessel access conditions, application
  windows, 10-day reply, 50-day decision with suspension, 10-day IFAP notification, financial
  corrections, 180-day demolition.
* `Portaria 238/2010 [decreto] art. 6` (36-month validity from 2010-04-15) and `[anexo]` arts. 6,
  7, 8 (INOV-Export recipients, 45 working-day decision, 9-month three-phase internship).

## Modelling choices
* Money in cents; percentages compared by cross-multiplication (exact, no rounding).
* Day counts are inputs (`Nat` days elapsed); none of these texts says whether days are
  continuous or working days, except Portaria 238/2010 art. 7 ("dias úteis"), whose count is
  likewise an input. Month/year periods use `addMonths` (corresponding day, clamped to month end).
* Judgment-laden facts (operational vessel, vocation, fluency, process complete, ...) are `Bool`
  inputs.
* Lei 73/2025 art. 11 n.º 2: "é elevado ao maior dos seguintes valores" is read as
  max(base maximum, 3 × benefit, [10 % turnover]): "elevado" never lowers the base maximum.
  Kept in units of 10⁻⁵ cent (`Law.scaled`) to avoid rounding the 10 %.
* Portaria 476/2001 art. 11 n.º 3 says the 120 days are "interrompido" by requests; we read
  interruption as restarting the count from the last reply (contrast: Portaria 1398/2009 art. 8
  says "suspenso", where elapsed days are kept). `interruption_ge_suspension` shows the two.

## Theorems
* `raisedMax_ge_base`, `turnover_only_A_collective`: n.º 2 never lowers the maximum; the 10 %
  turnover limb applies only to a)-sector legal persons.
* `frame_min_le_max`, `c_natural_equals_collective_max`, `ab_natural_below_collective`: in c) the
  natural-person maximum equals the legal-person one, unlike a) and b).
* `b_c_overlap` (note, see below).
* `transport_R1_iff_quarter_others`, `transport_readings_differ`: the 20 % cap "das despesas
  elegíveis" (which include the transport itself) equals 25 % of the other expenses.
* `promoter_share_ge_quarter`, `middle_instalments_le_55`.
* `overlap_H_I`, `classes_disjoint_except_H_I` (finding: writing error),
  `classes_cover_down_to_minus401`.
* `renounce_cliff`, `effectDate_after`.
* `inov_readings_differ` (note on art. 6 n.º 3).

## Findings
* Portaria 413/2001 [anexo] art. 5: «H - parcelas com pontuação compreendida entre -201 e 000
  pontos; I - parcelas com pontuação compreendida entre -401 e -200 pontos» — the ranges of H and I
  overlap, so -200 and -201 fit both; every other band is disjoint (`overlap_H_I`,
  `classes_disjoint_except_H_I`). It is a writing error with no effect on the benefit: below 201
  points there is none (anexo art. 1 n.º 2), so H and I are treated alike.

## Notes (not findings)
* Lei 73/2025 art. 11 n.º 1 c) is residual only to a) ("não o seja no âmbito das atividades
  referidas na alínea a)"), not to b); an infraction within an activity that is both insurance
  mediation and crowdfunding fits both b) and c) literally (`b_c_overlap`). Unlikely in practice.
* Lei 73/2025 art. 12 speaks of "graves ou muito graves", but Lei 73/2025 does not grade its
  contraordenações (art. 10); art. 13 n.º 2 equates them to "especialmente graves" and "muito
  graves" for the subsidiary regimes. The grade is an input here.
* Portaria 413/2001 art. 5: scores below -401 fall in no class; TABELA I altitude alone may give
  -900 points, but the full tables are "ver documento original", so whether such sums occur is not
  decided here.
* Portaria 238/2010 [anexo] art. 6 n.º 3 ("no caso de existirem candidatos com mais de 35 anos ...
  será analisada a experiência") sits beside the cumulative age limit of n.º 1 e) and opens
  "Sem prejuízo do disposto na alínea e)": either n.º 3 is dead text or an exception;
  `inov_readings_differ` shows the readings differ exactly for candidates over 35.
* Portaria 1402/2007 / 1393/2007 art. 2 n.º 4 counts from the portaria's entry into force, which
  is not stated in the DB text read; it is a parameter. N.º 5 (uniões de facto) defers to a future
  portaria: parameter.
* Portaria 476/2001 art. 13 h) cites "o despacho previsto no n.º 2 do artigo 11.º", which is the
  decision despacho — consistent.

## Left out
* Portaria 476/2001 anexo art. 10 n.os 1–2 (where and in what form to apply), art. 11 n.os 1–2
  (competence), art. 13 a), c)–e) and h)–j) (publicity, use of the grant, information, yearly
  reports, accounting, equality).
* Portaria 413/2001 anexo art. 4 n.º 4, last part (which body decides the reclamation).
* Portaria 91/2006 art. 2 n.º 1 (where and how to hand in the declaration).
* Portarias 1402/2007 and 1393/2007 art. 2 n.º 1 (the option is a request for registration).
* Portaria 1398/2009 anexo art. 8 n.º 2 (competence).
* Portaria 238/2010 anexo art. 7 n.º 1 and n.º 2 a) and c) (application period set each year; form
  and validation), art. 8 n.º 3 (no liability of AICEP for delays).
-/

namespace Law.Acts.Varios.P2041

open Law

/-- Corresponding-day month addition, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 73/2025 art. 11 — coimas -/

inductive Sector | a | b | c
  deriving DecidableEq, Repr

inductive Agent | collective | natural
  deriving DecidableEq, Repr

/-- Activity context of the infraction (inputs). -/
structure Context where
  /-- credit institutions, investment firms, CSDs, ..., crypto-asset providers, pension fund managers -/
  inA : Bool
  /-- insurance / reinsurance mediators (incl. ancillary) -/
  inB : Bool
  /-- crowdfunding service providers -/
  inC : Bool

/-- Source: Lei 73/2025 [corpo] art. 11 n.º 1 a) (vigor 1900-01-01). Sector a) applies. -/
def sectorA (k : Context) : Bool := k.inA
/-- Source: Lei 73/2025 [corpo] art. 11 n.º 1 b) (vigor 1900-01-01). b) applies when not in a). -/
def sectorB (k : Context) : Bool := k.inB && !k.inA
/-- Source: Lei 73/2025 [corpo] art. 11 n.º 1 c) (vigor 1900-01-01). c) applies when not in a)
(residual only to a), not to b)). -/
def sectorC (k : Context) : Bool := k.inC && !k.inA

/-- Source: Lei 73/2025 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents. -/
def frame : Sector → Agent → Cents × Cents
  | .a, .collective => (1000000, 500000000)
  | .a, .natural    => (500000, 250000000)
  | .b, .collective => (300000, 250000000)
  | .b, .natural    => (100000, 50000000)
  | .c, .collective => (250000, 50000000)
  | .c, .natural    => (40000, 50000000)

/-- Source: Lei 73/2025 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Raised maximum, in units of
10⁻⁵ cent: the greatest of the base maximum, 3 × economic benefit (incl. avoided losses), and —
only for a) and legal persons — 10 % of turnover per the last approved accounts. -/
def raisedMaxScaled (s : Sector) (ag : Agent) (benefit turnover : Cents) : Int :=
  let base := scaled (frame s ag).2 100000
  let ben := scaled (3 * benefit) 100000
  let tv := if s = .a ∧ ag = .collective then scaled turnover 10000 else 0
  max base (max ben tv)

theorem raisedMax_ge_base (s : Sector) (ag : Agent) (b t : Cents) :
    scaled (frame s ag).2 100000 ≤ raisedMaxScaled s ag b t := by
  unfold raisedMaxScaled; simp only; omega

theorem turnover_only_A_collective (s : Sector) (ag : Agent) (b t : Cents)
    (h : ¬ (s = .a ∧ ag = .collective)) :
    raisedMaxScaled s ag b t = max (scaled (frame s ag).2 100000) (scaled (3 * b) 100000) := by
  unfold raisedMaxScaled; simp only [h, if_false]
  cases s <;> cases ag <;> simp_all [frame, scaled] <;> omega

theorem frame_min_le_max (s : Sector) (ag : Agent) : (frame s ag).1 ≤ (frame s ag).2 := by
  cases s <;> cases ag <;> decide

theorem c_natural_equals_collective_max : (frame .c .natural).2 = (frame .c .collective).2 := rfl

theorem ab_natural_below_collective :
    (frame .a .natural).2 < (frame .a .collective).2 ∧
    (frame .b .natural).2 < (frame .b .collective).2 := by decide

/-- Note: b) and c) both apply when the activity is both insurance mediation and crowdfunding. -/
theorem b_c_overlap : ∃ k : Context, sectorB k = true ∧ sectorC k = true :=
  ⟨⟨false, true, true⟩, rfl, rfl⟩

theorem a_excludes_bc (k : Context) (h : sectorA k = true) :
    sectorB k = false ∧ sectorC k = false := by
  simp [sectorA, sectorB, sectorC] at *; simp [h]

/-! ## Lei 73/2025 art. 12 — publication -/

/-- Source: Lei 73/2025 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A final (definitiva or
transitada) conviction for at least one grave or muito grave contraordenação is published on the
competent authority's website. -/
def mustPublish (final graveOrMuitoGrave : Bool) : Bool := final && graveOrMuitoGrave

/-- Source: Lei 73/2025 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The information stays online for
five years from the date the conviction becomes final, and may not be indexed by search engines. -/
def onlineWindow (finalDate d : Date) : Prop :=
  finalDate ≤ d ∧ d < addMonths finalDate 60

/-- Source: Lei 73/2025 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Search-engine indexing allowed. -/
def indexingAllowed : Bool := false

/-! ## Portaria 476/2001 (IFOP regulation, annex) -/

inductive Expense
  | vessels | buildings | equipment | atpTransport | studies | operating | dissemination
  | training | overheads
  deriving DecidableEq, Repr

/-- Source: Portaria 476/2001 [anexo] art. 7 (vigor 1900-01-01). Every listed category a)–i) is
eligible; ATP transport (d) only if approved and certified under the ATP agreement. -/
def eligibleCategory (e : Expense) (atpCertified : Bool) : Bool :=
  match e with
  | .atpTransport => atpCertified
  | _ => true

/-- Source: Portaria 476/2001 [anexo] art. 7 d) (vigor 1900-01-01). Reading R1: transport ≤ 20 %
of total eligible expenses (transport included). -/
def transportCapR1 (transport others : Cents) : Prop := 100 * transport ≤ 20 * (transport + others)

/-- Source: Portaria 476/2001 [anexo] art. 7 d) (vigor 1900-01-01). Reading R2: transport ≤ 20 %
of the other eligible expenses. -/
def transportCapR2 (transport others : Cents) : Prop := 100 * transport ≤ 20 * others

theorem transport_R1_iff_quarter_others (t o : Cents) :
    transportCapR1 t o ↔ 4 * t ≤ o := by
  unfold transportCapR1 Cents at *; omega

theorem transport_readings_differ : transportCapR1 25 100 ∧ ¬ transportCapR2 25 100 := by
  unfold transportCapR1 transportCapR2; decide

/-- Source: Portaria 476/2001 [anexo] art. 9 (vigor 1900-01-01). Non-repayable IFOP grant of at most
75 % of eligible expenses; the promoter bears the national share. -/
def grantOk (grant eligible : Cents) : Prop := 0 ≤ grant ∧ 100 * grant ≤ 75 * eligible

/-- Source: Portaria 476/2001 [anexo] art. 9 (vigor 1900-01-01). Promoter's share. -/
def promoterShare (grant eligible : Cents) : Cents := eligible - grant

theorem promoter_share_ge_quarter (g e : Cents) (h : grantOk g e) :
    25 * e ≤ 100 * promoterShare g e := by
  unfold grantOk promoterShare Cents at *; omega

/-- Source: Portaria 476/2001 [anexo] art. 10 n.º 3 (vigor 2006-09-13). Reply to a request for
clarification within 15 days, unless another period is fixed. -/
def replyOnTime476 (fixed : Option Nat) (elapsed : Nat) : Prop := elapsed ≤ fixed.getD 15

/-- Source: Portaria 476/2001 [anexo] art. 10 n.º 4 (vigor 2006-09-13). Applications close on
2006-09-30. -/
def applicationOpen476 (d : Date) : Prop := d ≤ ⟨2006, 9, 30⟩

/-- Source: Portaria 476/2001 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Decision within 120 days of
presentation, only once the file is complete; requests interrupt (restart) the count. `daysSinceRestart`
counts from presentation or from the last answered request. `none` = the deadline does not run. -/
def decisionDeadline476 (complete : Bool) (daysSinceRestart : Nat) : Option Prop :=
  if complete then some (daysSinceRestart ≤ 120) else none

/-- Days available under interruption (restart after each pause of `before` days already used)
versus suspension (`before` days count). -/
def remainingInterruption (_before : Nat) : Nat := 120
def remainingSuspension (before : Nat) : Nat := 120 - before

theorem interruption_ge_suspension (b : Nat) : remainingSuspension b ≤ remainingInterruption b := by
  unfold remainingSuspension remainingInterruption; omega

/-- Source: Portaria 476/2001 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Protocol with IFADAP signed
within 30 days of receiving the grant notice. -/
def signatureOnTime (daysSinceNotice : Nat) : Prop := daysSinceNotice ≤ 30

/-- Source: Portaria 476/2001 [anexo] art. 12 n.os 2–3 (vigor 1900-01-01). Payment requires
regularised tax and social-security status and proof of payment of the expenses. -/
def mayPay (taxOk ssOk proofOfPayment : Bool) : Bool := taxOk && ssOk && proofOfPayment

/-- Source: Portaria 476/2001 [anexo] art. 12 n.os 4–5 (vigor 1900-01-01). First and last
instalments at least 25 % and 20 % of the grant, unless the protocol sets advance mechanisms. -/
def instalmentsOk (advance : Bool) (first last total : Cents) : Prop :=
  advance = true ∨ (25 * total ≤ 100 * first ∧ 20 * total ≤ 100 * last)

theorem middle_instalments_le_55 (f m l t : Cents) (hsum : f + m + l = t)
    (h : instalmentsOk false f l t) : 100 * m ≤ 55 * t := by
  unfold instalmentsOk at h
  rcases h with h | ⟨h1, h2⟩
  · cases h
  · unfold Cents at *; omega

/-- Source: Portaria 476/2001 [anexo] art. 13 b) (vigor 1900-01-01). Execution starts within 180
days of the protocol signature. -/
def startOnTime (daysSinceSignature : Nat) : Prop := daysSinceSignature ≤ 180

inductive Asset | structure_ | equipment
  deriving DecidableEq, Repr

/-- Source: Portaria 476/2001 [anexo] art. 13 f) (vigor 1900-01-01). Alienation or transfer of a
subsidised structure (10 years) or equipment (6 years) from acquisition needs prior authorisation
of the manager. -/
def alienationNeedsAuth (a : Asset) (acquired d : Date) : Prop :=
  d < addMonths acquired (12 * (match a with | .structure_ => 10 | .equipment => 6))

/-- Source: Portaria 476/2001 [anexo] art. 13 g) (vigor 1900-01-01). Final report to IFADAP within
one year of the material completion of the investment. -/
def reportOnTime (completion d : Date) : Prop := d ≤ addMonths completion 12

/-! ## Portaria 413/2001 (Douro vineyard classification) -/

/-- Source: Portaria 413/2001 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Changes communicated to the
CIRDD by 31 January of each year. -/
def changeCommOnTime (y : Nat) (d : Date) : Prop := d.y = y ∧ d ≤ ⟨y, 1, 31⟩

/-- Source: Portaria 413/2001 [anexo] art. 4 n.os 2–3 (vigor 1900-01-01). CIRDD circular (area and
class) sent by 15 May, with simultaneous edicts at the junta de freguesia. -/
def circularOnTime (y : Nat) (d : Date) : Prop := d.y = y ∧ d ≤ ⟨y, 5, 15⟩

/-- Source: Portaria 413/2001 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Written reclamation within
15 days of notification; no suspensive effect (the class applies meanwhile). -/
def reclamationOnTime (daysSinceNotice : Nat) : Prop := daysSinceNotice ≤ 15

/-- Source: Portaria 413/2001 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Suspensive effect. -/
def reclamationSuspends : Bool := false

inductive VClass | A | B | C | D | E | F | G | H | I
  deriving DecidableEq, Repr

/-- Source: Portaria 413/2001 [anexo] art. 5 (vigor 1900-01-01). Literal score ranges of each class
(sum of the art. 2 n.º 1 element scores). -/
def inClass : VClass → Int → Prop
  | .A, s => 1200 < s
  | .B, s => 1001 ≤ s ∧ s ≤ 1200
  | .C, s => 801 ≤ s ∧ s ≤ 1000
  | .D, s => 601 ≤ s ∧ s ≤ 800
  | .E, s => 401 ≤ s ∧ s ≤ 600
  | .F, s => 201 ≤ s ∧ s ≤ 400
  | .G, s => 1 ≤ s ∧ s ≤ 200
  | .H, s => -201 ≤ s ∧ s ≤ 0
  | .I, s => -401 ≤ s ∧ s ≤ -200

/-- Finding (writing error): H and I overlap exactly at -201 and -200. No effect on the benefit,
which starts at 201 points (anexo art. 1 n.º 2). -/
theorem overlap_H_I (s : Int) : inClass .H s ∧ inClass .I s ↔ s = -201 ∨ s = -200 := by
  simp only [inClass]; omega

/-- All other pairs of classes are disjoint. -/
theorem classes_disjoint_except_H_I (c₁ c₂ : VClass) (s : Int) (hne : c₁ ≠ c₂)
    (hHI : ¬ ((c₁ = .H ∧ c₂ = .I) ∨ (c₁ = .I ∧ c₂ = .H))) :
    ¬ (inClass c₁ s ∧ inClass c₂ s) := by
  cases c₁ <;> cases c₂ <;> simp_all [inClass] <;> omega

/-- Every score ≥ -401 has a class; below -401 none (see note). -/
theorem classes_cover_down_to_minus401 (s : Int) :
    (-401 ≤ s → ∃ c, inClass c s) ∧ (s < -401 → ∀ c, ¬ inClass c s) := by
  constructor
  · intro h
    by_cases hA : 1200 < s; · exact ⟨.A, hA⟩
    by_cases hB : 1001 ≤ s; · exact ⟨.B, hB, by omega⟩
    by_cases hC : 801 ≤ s; · exact ⟨.C, hC, by omega⟩
    by_cases hD : 601 ≤ s; · exact ⟨.D, hD, by omega⟩
    by_cases hE : 401 ≤ s; · exact ⟨.E, hE, by omega⟩
    by_cases hF : 201 ≤ s; · exact ⟨.F, hF, by omega⟩
    by_cases hG : 1 ≤ s; · exact ⟨.G, hG, by omega⟩
    by_cases hH : -201 ≤ s; · exact ⟨.H, hH, by omega⟩
    exact ⟨.I, h, by omega⟩
  · intro h c; cases c <;> simp only [inClass] <;> omega

/-! ## Portaria 91/2006 (special medicines co-payment for pensioners) -/

/-- Source: Portaria 91/2006 [decreto] art. 1 (vigor 1900-01-01). Pensioner qualifies on proof of
pensioner status and pension amount, declaring previous-year gross IRS income not above 14 × the
national minimum wage, and authorising verification (LGT art. 64 n.º 2 a)). -/
def eligible91 (proofOfPension authorises : Bool) (grossIncome smn : Cents) : Prop :=
  proofOfPension = true ∧ authorises = true ∧ grossIncome ≤ 14 * smn

theorem eligible91_threshold_inclusive (smn : Cents) :
    eligible91 true true (14 * smn) smn ∧ ¬ eligible91 true true (14 * smn + 1) smn := by
  unfold eligible91; simp only [Cents] at *; refine ⟨⟨trivial, trivial, Int.le_refl _⟩, ?_⟩
  intro h; have := h.2.2; omega

/-- Source: Portaria 91/2006 [decreto] art. 2 n.os 2–3 (vigor 1900-01-01). Declaration due by
31 March: every year for existing beneficiaries; for new beneficiaries (first application in year
`y0`) the first renewal is due by 31 March of `y0 + 1`. Late = caducity of the benefit. -/
def renewalOnTime (renewalYear : Nat) (d : Date) : Prop := d ≤ ⟨renewalYear, 3, 31⟩

/-- Source: Portaria 91/2006 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Year of the first renewal. -/
def firstRenewalYear (firstApplicationYear : Nat) : Nat := firstApplicationYear + 1

/-! ## Portarias 1402/2007 (SSMJ) and 1393/2007 (ADM) art. 2 -/

inductive OptionCase
  | marriage (d : Date)          -- n.º 3: date of the marriage
  | becameOfficial (d : Date)    -- n.º 3: acquisition of the status of funcionário/agente
  | currentADSE                  -- n.º 4: current officials who are ADSE titular beneficiaries
  | unionDeFacto                 -- n.º 5: deadline set by a future portaria

/-- Shared rule of art. 2 n.os 3–5 of both portarias: last day to exercise the option, given the
entry-into-force date and the (future) union-de-facto deadline. -/
def optionDeadlineRule (entry : Date) (unionDeadline : Option Date) : OptionCase → Option Date
  | .marriage d => some (addMonths d 3)
  | .becameOfficial d => some (addMonths d 3)
  | .currentADSE => some (addMonths entry 3)
  | .unionDeFacto => unionDeadline

/-- Source: Portaria 1402/2007 [corpo] art. 2 n.os 3–5 (vigor 1900-01-01). SSMJ option deadlines. -/
def optionDeadlineSSMJ := optionDeadlineRule
/-- Source: Portaria 1393/2007 [corpo] art. 2 n.os 3–5 (vigor 1900-01-01). ADM option deadlines. -/
def optionDeadlineADM := optionDeadlineRule

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Portaria 1402/2007 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Extraordinary-beneficiary
status takes effect on day 1 of the month after acceptance of the enrolment. -/
def effectDateSSMJ (acceptance : Date) : Date := firstOfNextMonth acceptance
/-- Source: Portaria 1393/2007 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Same for ADM. -/
def effectDateADM (acceptance : Date) : Date := firstOfNextMonth acceptance

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem effectDate_after (t : Date) (hv : t.valid = true) : t < effectDateSSMJ t := by
  have hd : t.d ≤ Date.daysInMonth t.y t.m := by
    unfold Date.valid at hv; simp at hv; omega
  have h31 := daysInMonth_le t.y t.m
  unfold effectDateSSMJ firstOfNextMonth
  show Date.key _ < Date.key _
  split <;> simp only [Date.key] <;> omega

/-- Source: Portaria 1402/2007 [corpo] art. 2 n.º 6 (vigor 1900-01-01). Officials who started on or
after 2006-01-01 may renounce at any time (definitively). -/
def mayRenounceSSMJ (startOfDuties : Date) : Prop := ⟨2006, 1, 1⟩ ≤ startOfDuties
/-- Source: Portaria 1393/2007 [corpo] art. 2 n.º 6 (vigor 1900-01-01). Same for ADM. -/
def mayRenounceADM (startOfDuties : Date) : Prop := ⟨2006, 1, 1⟩ ≤ startOfDuties

theorem renounce_cliff : ¬ mayRenounceSSMJ ⟨2005, 12, 31⟩ ∧ mayRenounceSSMJ ⟨2006, 1, 1⟩ := by
  unfold mayRenounceSSMJ; decide

/-- Source: Portaria 1402/2007 [corpo] art. 2 n.º 7 (vigor 1900-01-01). Family members meeting the
requirements are transferred along with the titular, while they keep the conditions. -/
def familyTransferredSSMJ (meetsRequirements : Bool) : Bool := meetsRequirements
/-- Source: Portaria 1393/2007 [corpo] art. 2 n.º 7 (vigor 1900-01-01). Same for ADM. -/
def familyTransferredADM (meetsRequirements : Bool) : Bool := meetsRequirements

/-! ## Portaria 1031/2009 art. 4 -/

/-- Source: Portaria 1031/2009 [corpo] art. 4 (vigor 1900-01-01). Applies to entries into higher
education from academic year 2012-2013 (identified by its first calendar year) inclusive. -/
def applies1031 (academicYearStart : Nat) : Prop := 2012 ≤ academicYearStart

/-! ## Portaria 1398/2009 (permanent cessation / scrapping of vessels) -/

/-- Source: Portaria 1398/2009 [anexo] art. 4 (vigor 1900-01-01). Specific access conditions:
≥ 75 days at sea in each of the two 12-month periods ending the month before the application;
age ≥ 20 years; operational (certificate); no gear ceded in the preceding 180 days. -/
def vesselEligible (daysAtSea1 daysAtSea2 age : Nat) (operational gearCeded : Bool) : Prop :=
  75 ≤ daysAtSea1 ∧ 75 ≤ daysAtSea2 ∧ 20 ≤ age ∧ operational = true ∧ gearCeded = false

/-- Source: Portaria 1398/2009 [anexo] art. 7 n.os 1, 3 (vigor 1900-01-01). Application date
admissible: initial period up to 2010-01-31, or a reopened one-month period (opened by notice),
never after 2010-12-31. -/
def applicationOpen1398 (entry : Date) (reopened : List Date) (d : Date) : Prop :=
  (entry ≤ d ∧ d ≤ ⟨2010, 1, 31⟩) ∨
  (∃ s ∈ reopened, s ≤ d ∧ d < addMonths s 1 ∧ d ≤ ⟨2010, 12, 31⟩)

theorem no_application_after_2010 (e : Date) (r : List Date) (d : Date)
    (h : ⟨2010, 12, 31⟩ < d) : ¬ applicationOpen1398 e r d := by
  intro hd
  rcases hd with ⟨_, h2⟩ | ⟨_, _, _, _, h3⟩
  · have h' : Date.key ⟨2010, 12, 31⟩ < d.key := h
    have h2' : d.key ≤ Date.key ⟨2010, 1, 31⟩ := h2
    simp only [Date.key] at h' h2'; omega
  · have h' : Date.key ⟨2010, 12, 31⟩ < d.key := h
    have h3' : d.key ≤ Date.key ⟨2010, 12, 31⟩ := h3
    simp only [Date.key] at h' h3'; omega

/-- Source: Portaria 1398/2009 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Reply within 10 days unless
another period is fixed; without a reply the file is archived. -/
def archived1398 (fixed : Option Nat) (replied : Bool) (elapsed : Nat) : Bool :=
  !replied && decide (fixed.getD 10 < elapsed)

/-- Source: Portaria 1398/2009 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Decision within 50 days of
the end of the application period, suspended while clarifications are pending. -/
def decisionOnTime1398 (daysSincePeriodEnd suspendedDays : Nat) : Prop :=
  daysSincePeriodEnd - suspendedDays ≤ 50

/-- Source: Portaria 1398/2009 [anexo] art. 8 n.º 3 (vigor 1900-01-01). IFAP notifies the promoter
within 10 days of learning of the final decision. -/
def ifapNotifyOnTime (days : Nat) : Prop := days ≤ 10

/-- Source: Portaria 1398/2009 [anexo] art. 10 (vigor 1900-01-01). Support after corrections:
minus the insurance indemnity (total loss between decision and deregistration); minus the
unamortised part of modernisation aid received in the 5 years before deregistration; minus the
temporary-cessation aid paid to the owner in the 24 months before deregistration (crew wage
compensation excluded). Clamped at 0 (the text does not say what happens below zero). -/
def correctedSupport (base insurance unamortisedModernisation cessationToOwner : Cents) : Cents :=
  max 0 (base - insurance - unamortisedModernisation - cessationToOwner)

/-- Source: Portaria 1398/2009 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Look-back windows:
modernisation aid within 5 years, temporary cessation within 24 months before deregistration. -/
def inLookback (months : Nat) (event deregistration : Date) : Prop :=
  event ≤ deregistration ∧ deregistration < addMonths event months

theorem correctedSupport_le_base (b i m c : Cents) (hi : 0 ≤ i) (hm : 0 ≤ m) (hc : 0 ≤ c)
    (hb : 0 ≤ b) : correctedSupport b i m c ≤ b := by
  unfold correctedSupport Cents at *; omega

/-- Source: Portaria 1398/2009 [anexo] art. 11 (vigor 1900-01-01). Demolition of the vessel with all
licensed gear within 180 days of the contract. -/
def demolitionOnTime (daysSinceContract : Nat) : Prop := daysSinceContract ≤ 180

/-! ## Portaria 238/2010 (INOV-Export) -/

/-- Source: Portaria 238/2010 [decreto] art. 6 (vigor 1900-01-01). Effects from 2010-04-15 for 36
months. -/
def inForce238 (d : Date) : Prop := ⟨2010, 4, 15⟩ ≤ d ∧ d < addMonths ⟨2010, 4, 15⟩ 36

theorem inForce238_end : addMonths ⟨2010, 4, 15⟩ 36 = ⟨2013, 4, 15⟩ := by decide

structure Candidate where
  degree : Bool
  vocation : Bool
  yearsTradeExperience : Nat
  legallyResident : Bool
  unemployed : Bool
  neverPermanentContract : Bool
  employedSeeking : Bool
  tradeTraining : Bool
  ageInStartYear : Nat
  fluentPtEn : Bool
  itSkills : Bool

/-- Source: Portaria 238/2010 [anexo] art. 6 n.os 1–2 (vigor 2011-04-13). Cumulative requirements
other than age, with the n.º 2 meaning of "desempregado / primeiro emprego / novo emprego". -/
def baseRequirements (c : Candidate) : Bool :=
  c.degree && (c.vocation || decide (3 ≤ c.yearsTradeExperience)) && c.legallyResident &&
  (c.unemployed || c.neverPermanentContract || (c.employedSeeking && c.tradeTraining)) &&
  c.fluentPtEn && c.itSkills

/-- Source: Portaria 238/2010 [anexo] art. 6 n.º 1 e) (vigor 2011-04-13). Literal reading: up to 35
years (inclusive) in the year the internship starts. -/
def eligibleStrict (c : Candidate) : Prop := baseRequirements c = true ∧ c.ageInStartYear ≤ 35

/-- Source: Portaria 238/2010 [anexo] art. 6 n.º 3 (vigor 2011-04-13). Exception reading: over-35
candidates may be admitted on the strength of their trade experience (a judgment input). -/
def eligibleWithException (c : Candidate) (experienceSufficient : Bool) : Prop :=
  baseRequirements c = true ∧ (c.ageInStartYear ≤ 35 ∨ experienceSufficient = true)

theorem inov_readings_differ (c : Candidate) (h : baseRequirements c = true) :
    (eligibleWithException c true ∧ ¬ eligibleStrict c) ↔ 35 < c.ageInStartYear := by
  unfold eligibleWithException eligibleStrict; simp [h]

/-- Source: Portaria 238/2010 [anexo] art. 7 n.º 2 b) (vigor 2011-04-13). AICEP decides within 45
working days after the application period closes. -/
def inovDecisionOnTime (workingDaysSinceClose : Nat) : Prop := workingDaysSinceClose ≤ 45

inductive Phase | training | internship | evaluation
  deriving DecidableEq, Repr

/-- Source: Portaria 238/2010 [anexo] art. 8 n.os 1–2 (vigor 1900-01-01). Three compulsory sequential
phases; the internship lasts nine months. -/
def phases : List Phase := [.training, .internship, .evaluation]

/-- Source: Portaria 238/2010 [anexo] art. 8 n.º 2 (vigor 1900-01-01). End of the nine months. -/
def internshipEnd (start : Date) : Date := addMonths start 9

/-- Source: Portaria 238/2010 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Completion requires
attending every phase (all compulsory). -/
def completed (attended : Phase → Bool) : Bool := phases.all attended

end Law.Acts.Varios.P2041
