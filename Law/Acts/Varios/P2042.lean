import Law.Common

/-!
# Varios batch 2042: Portarias 238/2010, 267/2012, 333/2012, 325-A/2012, 78/2013, 15/2014, 155/2014,
# 227/2014, 231/2014

## Articles formalized
* Portaria 238/2010 (INOV-Export) art. 10 (monthly bolsa = 2 × IAS; insurance and nine months of meal allowance;
  entity pays; may pay more), art. 11 (public share 70 % of the bolsa, 100 % of the n.º 1 b) costs; 36-month
  employer-contribution exemption on an open-ended hire; de minimis ceiling as a parameter), art. 12 (40 % advance,
  up to 40 % reimbursement, 20 % balance).
* Portaria 267/2012 art. 1 (twelve nuclear units of INFARMED; at most 27 flexible units).
* Portaria 333/2012 art. 4 (1 Dec – 31 Jan window, aviso deadline, eligible proposers, one school per region per
  proposer per year, 10 000 / 1 000 character limits), art. 8 (quorum of three, majority, president's casting vote).
* Portaria 325-A/2012 art. 6 (DGEG technical guide within 60 days of publication), art. 7 (18 months for licensed
  cogeneration plants, counted from entry into force).
* Portaria 78/2013 art. 3 (table of suspended PROF provisions; suspension at most two years).
* Portaria 15/2014 arts. 2-6 (prize payment routes by amount: ≤ 150 €, 150-5 000 €, ≥ 5 000 €, retail and
  multichannel, for Lotaria Instantânea, Totoloto, Totobola, Joker, Euromilhões).
* Portaria 155/2014 art. 9 (IG «Terras do Dão» yield caps 18 000 / 20 000 kg/ha, annual 25 % adjustment, excess
  without IG), art. 10 (minimum natural alcohol 10 % / 9,5 % Lafões; classic method), art. 11 (minimum acquired
  alcohol, same thresholds).
* Portaria 227/2014 art. 3 (CACS: eleven members, regulation within 20 days), art. 4 (reporting within 20 working
  days), art. 5 (entry into force 30 days after 2014-11-06).
* Portaria 231/2014 art. 8 (three-year term of the board president, chosen among CA presidents), art. 9 (simple
  majority with casting vote; substitution only if previously indicated), art. 11 (one-year rotating president
  among clinical directors), art. 12 (quorum, 48-hour notice, simple majority, substitutes do not vote, agenda rule).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). IAS, the public-administration meal allowance, insurance
  premium and the de minimis ceiling are parameters (not in the text).
* Months/years by `addMonths` (same day number, clamped to month end). "N dias após" = `addDays pub N` (the
  publication day is not counted). Working days (227/2014 art. 4) are an input count; no holiday calendar.
* 333/2012 art. 4: a school year is identified by the calendar year in which it ends; the window is 1 Dec of that
  year to 31 Jan of the next. The aviso deadline (n.º 6) is an extra input, both must hold.
* Votes: `yes`/`no` among the members who vote; "maioria" = more yes than no; a tie passes iff the president
  votes yes. For 231/2014 art. 12 n.º 3 "maioria simples dos membros presentes" a second reading (more than half
  of those present) is given and the two are shown to differ when someone abstains.
* 155/2014 art. 9 n.º 2: "o qual não pode exceder, em caso algum, 25% do rendimento previsto no número anterior"
  is read as capping the adjustment at ±25 % of the base yield. Read literally ("o qual" = the adjusted limit),
  the adjusted limit could not exceed a quarter of the base, so the n.º 1 limit itself could never be kept
  (`literal_adjustment_excludes_base`). Absurd literal reading of a drafting slip: note, not a finding.
* Alcohol in tenths of % vol; yields in kg, areas in m² (floor division where the IG quantity is computed).

## Findings
None.

## Notes
* 333/2012 art. 8: the jury has five members (art. 6, read in this session), so a seal can be awarded with two yes
  votes (`seal_with_two_votes`). The president is not required for quorum; a 2-2 tie with the president absent
  has no casting vote and nothing passes (`tie_without_president_fails`). Common drafting, not a finding.
* 15/2014: the three amount tiers leave no gap and do not overlap (`tiers_partition`); 150 € falls in the low
  tier and 5 000 € in the top one. In arts. 2, 4, 5, 6 the low retail tier is "[...]" (unchanged text not in
  this act), so it is `unspecified` here.
* 155/2014: Lafões thresholds (9,5 %) are lower than the general IG ones (10 %); n.º 3 is the special rule.
* 325-A/2012 arts. 6-7 and 78/2013 art. 3 are spent transitional periods (latest ends 2012-12-15, 2014-04-17,
  2015-02-07); formalized as deadlines anyway. 78/2013: effects from 2013-02-07 (art. 5, read in this session).
* 238/2010 art. 12: tranches sum to 100 % (`tranches_total`); b) is "até 40 %", so a short reimbursement is
  possible and the c) balance stays 20 %.
* Left out: purely organisational paragraphs (competences, minutes, homologation, publication duties).
-/

namespace Law.Acts.Varios.P2042

open Law

def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Portaria 238/2010 (INOV-Export) -/

/-- Source: Portaria 238/2010 [anexo] art. 10 n.º 1 a) (vigor 1900-01-01). Monthly internship bolsa: twice the IAS. -/
def monthlyBolsa (ias : Cents) : Cents := 2 * ias

/-- Source: Portaria 238/2010 [anexo] art. 10 n.º 1 b) (vigor 1900-01-01). Meal allowance is eligible for nine months. -/
def mealAllowanceMonths : Nat := 9

/-- Eligible costs of one internship. `months` is the duration of the bolsa (from the start of the 1st phase). -/
structure InternCosts where
  months : Nat
  ias : Cents
  /-- Work-accident insurance premium actually paid. -/
  insurance : Cents
  /-- Monthly meal allowance of public-administration workers. -/
  mealPA : Cents
  /-- What the entity actually pays per month as bolsa (may be higher, n.º 3). -/
  paidBolsa : Cents

/-- Source: Portaria 238/2010 [anexo] art. 10 n.º 1 a) (vigor 1900-01-01). Eligible bolsa total. -/
def eligibleBolsa (c : InternCosts) : Cents := monthlyBolsa c.ias * c.months

/-- Source: Portaria 238/2010 [anexo] art. 10 n.º 1 b) (vigor 1900-01-01). Other eligible costs: insurance plus
nine months of meal allowance (capped by the internship duration). -/
def eligibleOther (c : InternCosts) : Cents := c.insurance + c.mealPA * (min mealAllowanceMonths c.months)

/-- Source: Portaria 238/2010 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Amount paid above the n.º 1 bolsa, borne
entirely by the entity. -/
def excessOverBolsa (c : InternCosts) : Cents :=
  max 0 ((c.paidBolsa - monthlyBolsa c.ias) * c.months)

/-- Source: Portaria 238/2010 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Public share of the bolsa: 70 %. -/
def publicBolsaRate : Rate := 70000

/-- Source: Portaria 238/2010 [anexo] art. 11 n.º 1 (vigor 1900-01-01). n.º 2 (100 % of the art. 10 n.º 1 b) costs)
and n.º 4 (de minimis ceiling, a parameter): public support in units of 10⁻⁵ cent. -/
def publicSupport (c : InternCosts) (deMinimisRoom : Cents) : Int :=
  min (scaled (eligibleBolsa c) publicBolsaRate + scaled (eligibleOther c) 100000)
      (scaled deMinimisRoom 100000)

/-- Source: Portaria 238/2010 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Months of exemption from employer social
security contributions: 36 when the intern is hired without term at the end of the internship. -/
def ssExemptionMonths (hiredOpenEndedAtEnd : Bool) : Nat := if hiredOpenEndedAtEnd then 36 else 0

/-- Entity's own cost (10⁻⁵ cent) when the de minimis ceiling does not bind: 30 % of the bolsa plus the excess. -/
def entityCost (c : InternCosts) : Int :=
  scaled (eligibleBolsa c) (100000 - publicBolsaRate) + scaled (excessOverBolsa c) 100000

theorem entity_pays_total_minus_public (c : InternCosts) (room : Cents)
    (h : scaled (eligibleBolsa c) publicBolsaRate + scaled (eligibleOther c) 100000 ≤ scaled room 100000) :
    publicSupport c room + entityCost c =
      scaled (eligibleBolsa c + eligibleOther c + excessOverBolsa c) 100000 := by
  unfold publicSupport entityCost at *
  rw [Int.min_eq_left h]
  simp only [scaled, publicBolsaRate]
  rw [Int.add_mul, Int.add_mul]
  omega

/-- Source: Portaria 238/2010 [anexo] art. 12 a) (vigor 1900-01-01). Advance: 40 % of the approved support of each
internship actually started, on receipt of the AICEP-stamped contract. -/
def advance (approved : Cents) (started contractVisado : Bool) : Int :=
  if started && contractVisado then scaled approved 40000 else 0

/-- Source: Portaria 238/2010 [anexo] art. 12 b) (vigor 1900-01-01). Reimbursement: up to 40 % of the approved total,
limited to the public share of expenditure proven as paid. -/
def reimbursement (approved provenPublicShare : Cents) : Int :=
  min (scaled approved 40000) (scaled (max 0 provenPublicShare) 100000)

/-- Source: Portaria 238/2010 [anexo] art. 12 c) (vigor 1900-01-01). Balance: the remaining 20 %, on proven expense. -/
def balance (approved : Cents) (proven : Bool) : Int := if proven then scaled approved 20000 else 0

theorem tranches_total (a p : Int) (hp : a ≤ p) (ha : 0 ≤ a) :
    advance a true true + reimbursement a p + balance a true = scaled a 100000 := by
  simp only [advance, reimbursement, balance, scaled, Bool.and_self, if_true]
  have : max 0 p = p := Int.max_eq_right (Int.le_trans ha hp)
  rw [this, Int.min_eq_left (by omega)]
  omega

/-! ## Portaria 267/2012 (INFARMED) -/

/-- Source: Portaria 267/2012 [anexo] art. 1 n.º 1 (vigor 2025-01-04). Number of nuclear organic units listed (a)–l)). -/
def nuclearUnits : Nat := 12

/-- Source: Portaria 267/2012 [anexo] art. 1 n.º 2 (vigor 2025-01-04). The board may keep at most 27 flexible units. -/
def flexibleUnitsAllowed (n : Nat) : Bool := n ≤ 27

theorem max_total_units : ∀ n, flexibleUnitsAllowed n = true → nuclearUnits + n ≤ 39 := by
  intro n h; simp only [flexibleUnitsAllowed, decide_eq_true_eq] at h; simp only [nuclearUnits]; omega

/-! ## Portaria 333/2012 (selo Escola Voluntária) -/

/-- Source: Portaria 333/2012 [anexo] art. 4 n.º 3 (vigor 2014-11-29). Who may propose a school. -/
inductive Proposer
  | schoolOrSchoolAssociation | teachersProfAssociation | parentsAssociation | studentsAssociation
  | municipalEducationCouncil | other
  deriving DecidableEq, Repr

/-- Source: Portaria 333/2012 [anexo] art. 4 n.º 3 (vigor 2014-11-29). Eligible proposers. -/
def Proposer.eligible : Proposer → Bool
  | .other => false
  | _ => true

/-- An application, for the school year ending in calendar year `schoolYearEnd`. -/
structure Application where
  proposer : Proposer
  schoolYearEnd : Nat
  submitted : Date
  electronic : Bool
  /-- Number of other schools this proposer already proposed for the same region and school year. -/
  sameRegionSameYear : Nat
  descriptionChars : Nat
  summaryChars : Nat

/-- Source: Portaria 333/2012 [anexo] art. 4 n.º 2 (vigor 2014-11-29). Window 1 Dec – 31 Jan immediately after the
school year concerned. -/
def inWindow (schoolYearEnd : Nat) (d : Date) : Bool :=
  decide (Date.mk schoolYearEnd 12 1 ≤ d) && decide (d ≤ Date.mk (schoolYearEnd + 1) 1 31)

/-- Source: Portaria 333/2012 [anexo] art. 4 n.º 4 (vigor 2014-11-29). n.º 5 (10 000 / 1 000 characters) and n.º 6
(aviso deadline): admissibility of an application. -/
def admissible (a : Application) (avisoDeadline : Date) : Bool :=
  a.proposer.eligible && a.electronic && inWindow a.schoolYearEnd a.submitted &&
  decide (a.submitted ≤ avisoDeadline) && a.sameRegionSameYear == 0 &&
  decide (a.descriptionChars ≤ 10000) && decide (a.summaryChars ≤ 1000)

/-- If the aviso sets a deadline before 1 December, no application can be admitted. -/
theorem early_aviso_blocks (a : Application) (dl : Date)
    (h : dl < Date.mk a.schoolYearEnd 12 1) : admissible a dl = false := by
  simp only [admissible, inWindow, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h1 : Date.mk a.schoolYearEnd 12 1 ≤ a.submitted
  · by_cases h2 : a.submitted ≤ dl
    · exfalso
      have k1 : (Date.mk a.schoolYearEnd 12 1).key ≤ a.submitted.key := h1
      have k2 : a.submitted.key ≤ dl.key := h2
      have k3 : dl.key < (Date.mk a.schoolYearEnd 12 1).key := h
      omega
    · simp_all
  · simp_all

/-- Source: Portaria 333/2012 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Quorum: at least three members present. -/
def juryQuorum (present : Nat) : Bool := present ≥ 3

/-- Source: Portaria 333/2012 [anexo] art. 8 n.º 3 (vigor 1900-01-01). n.º 4: majority of votes, one vote each,
president's casting vote on a tie (`presidentYes = none` when the president is absent). -/
def juryPasses (present yes no : Nat) (presidentYes : Option Bool) : Bool :=
  juryQuorum present && yes + no ≤ present &&
  (decide (yes > no) || (yes == no && presidentYes == some true))

/-- Jury of five (art. 6): a seal can be awarded with only two yes votes. -/
theorem seal_with_two_votes : juryPasses 3 2 1 none = true := by decide

theorem tie_without_president_fails : juryPasses 4 2 2 none = false := by decide

/-! ## Portaria 325-A/2012 (cogeneration) -/

/-- Source: Portaria 325-A/2012 [corpo] art. 6 (vigor 1900-01-01). Deadline for publishing the DGEG technical guide:
60 days from publication. -/
def guideDeadline (publication : Date) : Date := Date.addDays publication 60

/-- Source: Portaria 325-A/2012 [corpo] art. 7 (vigor 1900-01-01). Plants licensed on the entry-into-force date have
18 months from that date to comply with art. 17.º-B of Portaria 140/2012. -/
def complianceDeadline (entryIntoForce : Date) (licensedAtEntry : Bool) : Option Date :=
  if licensedAtEntry then some (addMonths entryIntoForce 18) else none

/-- Publication 2012-10-16 (DR header); entry into force the next day (art. 9, read in this session). -/
example : guideDeadline ⟨2012, 10, 16⟩ = ⟨2012, 12, 15⟩ := by decide
example : complianceDeadline ⟨2012, 10, 17⟩ true = some ⟨2014, 4, 17⟩ := by decide

/-! ## Portaria 78/2013 (PROF suspension) -/

/-- One line of the table: PROF, approving Decreto Regulamentar (number, year), the single suspended article and
the suspended range. -/
structure SuspensionEntry where
  prof : String
  drNum : Nat
  drYear : Nat
  single : Nat
  rangeFrom : Nat
  rangeTo : Nat

/-- Source: Portaria 78/2013 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Provisions of the PROF regulations suspended
during their revision. -/
def suspended : List SuspensionEntry := [
  ⟨"Alto Minho", 16, 2007, 41, 43, 47⟩, ⟨"Baixo Minho", 17, 2007, 35, 37, 41⟩,
  ⟨"AMP e Entre Douro e Vouga", 42, 2007, 39, 41, 45⟩, ⟨"Tâmega", 41, 2007, 41, 43, 47⟩,
  ⟨"Barroso e Padrela", 3, 2007, 33, 35, 39⟩, ⟨"Nordeste", 2, 2007, 37, 39, 43⟩,
  ⟨"Douro", 4, 2007, 43, 45, 49⟩, ⟨"Centro Litoral", 11, 2006, 36, 38, 42⟩,
  ⟨"Dão e Lafões", 7, 2006, 36, 38, 42⟩, ⟨"Beira Interior Norte", 12, 2006, 40, 42, 46⟩,
  ⟨"Pinhal Interior Norte", 9, 2006, 38, 40, 44⟩, ⟨"Pinhal Interior Sul", 8, 2006, 27, 29, 33⟩,
  ⟨"Beira Interior Sul", 10, 2006, 32, 34, 38⟩, ⟨"Oeste", 14, 2006, 38, 40, 44⟩,
  ⟨"Ribatejo", 16, 2006, 39, 41, 45⟩, ⟨"Área Metropolitana de Lisboa", 15, 2006, 42, 44, 48⟩,
  ⟨"Alto Alentejo", 37, 2007, 36, 38, 42⟩, ⟨"Alentejo Central", 36, 2007, 44, 46, 50⟩,
  ⟨"Alentejo Litoral", 39, 2007, 40, 42, 46⟩, ⟨"Baixo Alentejo", 18, 2006, 32, 34, 38⟩,
  ⟨"Algarve", 17, 2006, 36, 38, 42⟩ ]

/-- Every PROF loses the same shape of provisions: article N and N+2 to N+6 (N+1 is kept). -/
theorem uniform_pattern :
    suspended.length = 21 ∧
    suspended.all (fun e => e.rangeFrom == e.single + 2 && e.rangeTo == e.single + 6) = true := by decide

/-- Is article `art` of the PROF approved by DR `num/year` suspended? -/
def isSuspendedArticle (num year art : Nat) : Bool :=
  suspended.any fun e => e.drNum == num && e.drYear == year &&
    (art == e.single || (e.rangeFrom ≤ art && art ≤ e.rangeTo))

/-- Source: Portaria 78/2013 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The suspension lasts while the revision is
ongoing and at most two years from the start of effects. -/
def suspensionActive (effects d : Date) (revisionOngoing : Bool) : Bool :=
  revisionOngoing && decide (effects ≤ d) && decide (d < addYears effects 2)

/-- Effects from 2013-02-07 (art. 5): the suspension has lapsed by 2015-02-07 in any case. -/
theorem suspension_lapsed : suspensionActive ⟨2013, 2, 7⟩ ⟨2015, 2, 7⟩ true = false := by decide

example : isSuspendedArticle 16 2007 42 = false := by decide

/-! ## Portaria 15/2014 (Santa Casa games: prize payment) -/

inductive PrizeRoute
  | unspecified        -- paragraph not reproduced ("[...]") in this act
  | terminalCash       -- paid by the mediator / Departamento de Jogos at the terminal
  | cardAutomatic      -- credited automatically to the player card
  | bankTransfer       -- transfer to the bank account indicated / associated with the card
  | scmlTransferWithId -- at the Departamento de Jogos, transfer after personal identification
  deriving DecidableEq, Repr

/-- 150 €, in cents. -/
def eur150 : Int := 15000
/-- 5 000 €, in cents. -/
def eur5000 : Int := 500000

/-- Shared shape of the three tiers. -/
def tier (low : PrizeRoute) (x : Cents) : PrizeRoute :=
  if x ≤ eur150 then low else if x < eur5000 then .bankTransfer else .scmlTransferWithId

theorem tiers_partition (x : Int) :
    (x ≤ eur150 ∧ ¬ x > eur150) ∨ (eur150 < x ∧ x < eur5000) ∨ (eur5000 ≤ x ∧ ¬ x < eur5000) := by
  simp only [eur150, eur5000]; omega

/-- Source: Portaria 15/2014 [corpo] art. 2 (vigor 1900-01-01). Lotaria Instantânea art. 7 n.º 1 b)-c): paper
tickets (n.º 1 a) not reproduced). -/
def lotariaPaper (x : Cents) : PrizeRoute := tier .unspecified x

/-- Source: Portaria 15/2014 [corpo] art. 2 (vigor 1900-01-01). Lotaria Instantânea art. 7 n.º 2 b)-c): player-card
channel (n.º 2 a) not reproduced). -/
def lotariaCard (x : Cents) : PrizeRoute := tier .unspecified x

/-- Source: Portaria 15/2014 [corpo] art. 3 (vigor 1900-01-01). Totoloto art. 18 n.º 3 b), c), e): retail receipts. -/
def totolotoRetail (x : Cents) : PrizeRoute := tier .terminalCash x

/-- Source: Portaria 15/2014 [corpo] art. 3 (vigor 1900-01-01). Totoloto art. 18 n.º 6: multichannel / internet. -/
def totolotoOnline (x : Cents) : PrizeRoute := tier .cardAutomatic x

/-- Source: Portaria 15/2014 [corpo] art. 4 (vigor 1900-01-01). Totobola art. 19 n.º 3 c), e) and n.º 6. -/
def totobola (online : Bool) (x : Cents) : PrizeRoute :=
  tier (if online then .cardAutomatic else .unspecified) x

/-- Source: Portaria 15/2014 [corpo] art. 5 (vigor 1900-01-01). Joker art. 15 n.º 3 c), e) and n.º 6. -/
def joker (online : Bool) (x : Cents) : PrizeRoute :=
  tier (if online then .cardAutomatic else .unspecified) x

/-- Source: Portaria 15/2014 [corpo] art. 6 (vigor 1900-01-01). Euromilhões art. 18 n.º 3 c), e) and n.º 6. -/
def euromilhoes (online : Bool) (x : Cents) : PrizeRoute :=
  tier (if online then .cardAutomatic else .unspecified) x

/-- The boundaries: exactly 150 € stays in the low tier, exactly 5 000 € requires identification at the SCML. -/
theorem boundaries : totolotoRetail 15000 = .terminalCash ∧ totolotoRetail 15001 = .bankTransfer ∧
    totolotoRetail 499999 = .bankTransfer ∧ totolotoRetail 500000 = .scmlTransferWithId := by decide

/-- Identification at the SCML is required exactly from 5 000 €, in every game and channel. -/
theorem id_iff_5000 (low : PrizeRoute) (h : low ≠ .scmlTransferWithId) (x : Int) :
    tier low x = .scmlTransferWithId ↔ eur5000 ≤ x := by
  unfold tier eur150 eur5000
  by_cases h1 : x ≤ 15000
  · simp only [h1, if_true]; constructor
    · intro e; exact absurd e h
    · intro; omega
  · by_cases h2 : x < 500000
    · simp only [h1, h2, if_true, if_false]; constructor
      · intro e; cases e
      · intro; omega
    · simp only [h1, h2, if_false]; exact ⟨fun _ => by omega, fun _ => trivial⟩

/-! ## Portaria 155/2014 (IG «Terras do Dão») -/

inductive Grape | red | white deriving DecidableEq, Repr

/-- Source: Portaria 155/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Maximum yield, kg per hectare. -/
def baseYield : Grape → Nat
  | .red => 18000
  | .white => 20000

/-- Source: Portaria 155/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Annual adjustment by IVV on the certifier's
proposal, at most 25 % of the base yield either way (purposive reading). -/
def adjustmentOk (g : Grape) (adjusted : Nat) : Bool :=
  decide (4 * adjusted ≤ 5 * baseYield g) && decide (3 * baseYield g ≤ 4 * adjusted)

/-- Literal reading of n.º 2: the adjusted limit itself may not exceed 25 % of the base yield. -/
def adjustmentOkLiteral (g : Grape) (adjusted : Nat) : Bool := decide (4 * adjusted ≤ baseYield g)

theorem literal_adjustment_excludes_base (g : Grape) :
    adjustmentOkLiteral g (baseYield g) = false ∧ adjustmentOk g (baseYield g) = true := by
  cases g <;> decide

theorem max_adjusted_yield : adjustmentOk .red 22500 = true ∧ adjustmentOk .red 22501 = false ∧
    adjustmentOk .white 25000 = true ∧ adjustmentOk .white 25001 = false := by decide

/-- Source: Portaria 155/2014 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Quantity that keeps the IG (up to the
limit, `limitKgHa` the applicable per-hectare limit, `areaM2` in m²) and the excess, which may go to wine without
IG if it meets that product's characteristics. -/
def igSplit (productionKg limitKgHa areaM2 : Nat) : Nat × Nat :=
  let cap := limitKgHa * areaM2 / 10000
  (min productionKg cap, productionKg - min productionKg cap)

theorem igSplit_conserves (p l a : Nat) : (igSplit p l a).1 + (igSplit p l a).2 = p := by
  simp only [igSplit]; omega

inductive WineKind | stillWine | sparklingBase | sparkling deriving DecidableEq, Repr

/-- Source: Portaria 155/2014 [decreto] art. 10 n.º 2 (vigor 1900-01-01). n.º 3: minimum natural alcohol of musts,
tenths of % vol: 10 % for the IG, 9,5 % with the «Terras de Lafões» sub-region mention. -/
def minNaturalAlcohol (lafoes : Bool) : Nat := if lafoes then 95 else 100

/-- Source: Portaria 155/2014 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Must and method requirements: natural alcohol
threshold, and the classic method for sparkling wine. -/
def vinificationOk (k : WineKind) (lafoes : Bool) (naturalAlc : Nat) (classicMethod : Bool) : Bool :=
  decide (naturalAlc ≥ minNaturalAlcohol lafoes) && (k != .sparkling || classicMethod)

/-- Source: Portaria 155/2014 [decreto] art. 11 n.º 1 (vigor 1900-01-01). n.º 2: minimum acquired alcohol of the
wine, tenths of % vol (10 % / 9,5 % Lafões). n.º 3-4 (other legal characteristics, organoleptic) are inputs. -/
def productOk (lafoes : Bool) (acquiredAlc : Nat) (otherLegalChars organolepticOk : Bool) : Bool :=
  decide (acquiredAlc ≥ minNaturalAlcohol lafoes) && otherLegalChars && organolepticOk

/-- A 9,8 % wine qualifies only with the Lafões mention. -/
example : productOk true 98 true true = true ∧ productOk false 98 true true = false := by decide

/-! ## Portaria 227/2014 (health procurement) -/

/-- Source: Portaria 227/2014 [corpo] art. 3 n.º 3 (vigor 2025-04-16). CACS members: SPMS (presides), IGAS,
INFARMED, DGS, DE-SNS, ACSS, plus one for each of five ULS (rotating, yearly). -/
def cacsMembers : Nat := 6 + 5

/-- Source: Portaria 227/2014 [corpo] art. 3 n.º 7 (vigor 2025-04-16). Regulation drawn up within 20 days of the
appointment of the representatives. -/
def regulationDeadline (appointment : Date) : Date := Date.addDays appointment 20

/-- Source: Portaria 227/2014 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Contracts under framework agreements and other
special instruments are reported to SPMS within 20 working days of signature. -/
def reportedOnTime (workingDaysAfterSignature : Nat) : Bool := workingDaysAfterSignature ≤ 20

/-- Source: Portaria 227/2014 [corpo] art. 5 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce227 (publication : Date) : Date := Date.addDays publication 30

/-- Published 2014-11-06 (DR header). -/
example : entryIntoForce227 ⟨2014, 11, 6⟩ = ⟨2014, 12, 6⟩ := by decide

/-! ## Portaria 231/2014 (GHIPOFG) -/

/-- Source: Portaria 231/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). The board president is appointed for three
years from among the CA presidents of the group's entities. -/
def boardPresidentTermEnd (appointedOn : Date) (isCAPresidentOfMember : Bool) : Option Date :=
  if isCAPresidentOfMember then some (addYears appointedOn 3) else none

/-- Simple majority among those voting, president's casting vote on a tie. -/
def simpleMajority (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (yes == no && presidentYes)

/-- Source: Portaria 231/2014 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Board decisions: simple majority with the
president's casting vote. -/
def boardPasses (yes no : Nat) (presidentYes : Bool) : Bool := simpleMajority yes no presidentYes

/-- Source: Portaria 231/2014 [anexo] art. 9 n.º 3 (vigor 1900-01-01). An absent board member may be replaced only by
a member of a CA of the group's entities previously indicated by the absent member. -/
def boardSubstituteOk (isCAMemberOfGroup previouslyIndicated : Bool) : Bool :=
  isCAMemberOfGroup && previouslyIndicated

/-- Source: Portaria 231/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The technical-council president serves one
year, rotating among the clinical directors (nurse directors, also members per art. 10, are not eligible). -/
def techPresidentTermEnd (start : Date) (isClinicalDirector : Bool) : Option Date :=
  if isClinicalDirector then some (addYears start 1) else none

/-- Source: Portaria 231/2014 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Extraordinary meeting: convened by a majority of
the members or by the board president, with at least 48 hours' notice. -/
def extraordinaryOk (members conveners : Nat) (byBoardPresident : Bool) (noticeHours : Nat) : Bool :=
  (decide (2 * conveners > members) || byBoardPresident) && decide (noticeHours ≥ 48)

/-- Source: Portaria 231/2014 [anexo] art. 12 n.º 3 (vigor 1900-01-01). n.º 4: quorum of a majority of members;
simple majority of those present with casting vote; substitutes do not vote. -/
def techPasses (members presentTitular yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (2 * presentTitular > members) && decide (yes + no ≤ presentTitular) && simpleMajority yes no presidentYes

/-- Alternative reading of n.º 3: more than half of those present must vote yes. -/
def techPassesAbsolute (members presentTitular yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (2 * presentTitular > members) && decide (yes + no ≤ presentTitular) &&
  (decide (2 * yes > presentTitular) || (2 * yes == presentTitular && presidentYes))

/-- The readings differ when members abstain: 7 members, 5 present, 2 yes, 1 no. -/
theorem art12_readings_differ :
    techPasses 7 5 2 1 false = true ∧ techPassesAbsolute 7 5 2 1 false = false := by decide

/-- Without abstentions the two readings agree. -/
theorem art12_readings_agree (m p y n : Nat) (b : Bool) (h : y + n = p) :
    techPasses m p y n b = techPassesAbsolute m p y n b := by
  have e1 : decide (y > n) = decide (2 * y > p) := by
    subst h; exact decide_eq_decide.mpr (by omega)
  have e2 : (y == n) = (2 * y == p) := by
    subst h
    cases hh : (y == n) <;> cases hh2 : (2 * y == y + n) <;> simp_all <;> omega
  simp only [techPasses, techPassesAbsolute, simpleMajority, e1, e2]

/-- Source: Portaria 231/2014 [anexo] art. 12 n.º 6 (vigor 1900-01-01). Only agenda items may be considered, unless
in an ordinary meeting the urgency of another matter is recognised. -/
def mayConsider (onAgenda ordinaryMeeting urgencyRecognised : Bool) : Bool :=
  onAgenda || (ordinaryMeeting && urgencyRecognised)

end Law.Acts.Varios.P2042
