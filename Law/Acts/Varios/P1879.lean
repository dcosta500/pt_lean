import Law.Common

/-!
# Varios batch 1879: DL 3/2010 arts. 3-D, 4, 5 (bank fees), DL 122/2010 (nursing career), DL 220/2012 (CLP),
# DL 24/2019 art. 8, DL 122/2024 (Agência para o Clima), DL 101/2025 (DGEPA), DR 2-A/2021 (IVAucher),
# DRR 21/87/M art. 5

## Articles formalized
* DL 3/2010 arts. 3-D (no fee for photocopies / second copies; coin deposits ≤ 2 %; e-money top-up fee ≤ transfer
  fee; one default fee per guarantee and month), 4 (coima frame by reference to DL 433/82 art. 17 n.os 1-2; attempt
  and negligence halve minimum and maximum), 5 (Banco de Portugal competent; proceeds to the State, or to the Fundo
  de Garantia de Depósitos when a credit institution is condemned).
* DL 122/2010 arts. 3 (enfermeiros principais 10 %-25 % of the nurses needed; above 20 % needs a reasoned proposal and
  favourable prior opinion), 5 n.º 2 (repositioning dates 2011/2012/2013 by category).
* DL 220/2012 arts. 11 (120-day period, suspended during requests for further elements), 14 (severity of each
  alínea; publicity when the concrete coima exceeds half the abstract maximum), 16 (instructing and deciding entity;
  regime for accessory sanctions and distribution of proceeds).
* DL 24/2019 art. 8 (emoluments due except for alíneas g) and h); certificate i) free to the supervising
  authorities).
* DL 122/2024 arts. 7 (board of 4, nominations 3 + 1, 3-year terms, licenciatura minimum), 10 (80 % / 70 % of the
  president's base pay), 11 (team heads paid as 2nd-grade intermediate managers), 13 (waiver of recovery up to
  100 €), 21 (20 days after publication on 2024-12-31), 26 (negotiation procedures for one year from entry into
  force), 30 (transitional 80 % / 65 % of the vogal's base pay).
* DL 101/2025 arts. 16 (40 days from entry into force), 18 (negotiation procedures for 24 months).
* DR 2-A/2021 arts. 5 (eligibility; classification valid only up to day 24 of the month after the last accumulation
  month), 9 (benefit = 50 % of the value capped at the available benefit; refund within 2 business days).
* DRR 21/1987/M [anexo] art. 5 (30-day decision period, extendable once by 30 days when clarifications were asked).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; last day X + N calendar days. "Durante o período de
  um ano / 24 meses a contar da entrada em vigor": the entry day is the first day; the period ends the day before the
  same calendar day one year / 24 months later.
* Entry into force read from the DB: DL 122/2024 art. 34 n.º 1 (day after publication, 2024-12-31 → 2025-01-01);
  DL 101/2025 art. 21 (first day of the month after publication, 2025-09-08 → 2025-10-01).
* DL 3/2010 art. 4 n.º 1 refers to DL 433/82 art. 17 n.os 1-2. N.º 2 gives no minimum for legal persons; the
  minimum of n.º 1 (3,74 €) is used for both. Halved limits are compared exactly (2 × coima against the full limits).
* DL 3/2010 art. 3-D n.º 4: «a comissão associada ao incumprimento que ocorrer em primeiro lugar»: same-day defaults
  are not ordered by the text; here every default on the earliest day of the month (for that guarantee) is chargeable.
* DL 220/2012 art. 11 n.º 4 does not say from when the 120 days run nor when the suspension (n.º 5) ends: start date
  and number of suspended days are inputs.
* DL 122/2010 art. 3: counts of posts are natural numbers and the percentages are applied without rounding.
* DR 2-A/2021 art. 9 n.º 4: business days are Monday-Friday that are not holidays (holiday calendar a parameter).
* Judgement criteria (idoneidade, mérito, «comprovada»...) are `Bool` inputs. Pay bases (president / vogal base pay,
  representation expenses) are parameters.

## Findings
None.

## Notes (not findings)
* `art3_unsatisfiable_small`, `art3_four_needs_opinion`: withdrawn as a finding. DL 122/2010 art. 3
  n.º 1 sets the posts of enfermeiro principal at «um mínimo de 10 %» and «um máximo de 25 % do
  número total de enfermeiros», which no whole number meets for 1, 2 or 3 nurses. The category no
  longer exists: DL 71/2019 art. 4 gave a new text to DL 248/2009 art. 7, whose categories are now
  «Enfermeiro», «Enfermeiro especialista» and «Enfermeiro gestor». The DB still prints art. 3 as in
  force because DL 71/2019 art. 12 c) revoked only «Os artigos 4.º, 6.º e 7.º» of DL 122/2010.
* DL 3/2010 art. 4 n.º 2 halves the collective maximum 44 891,81 € to 22 445,905 €, half a cent below the
  22 445,91 € of DL 433/82 art. 17 n.º 3 (euro-conversion rounding, `art4_collective_half_vs_art17n3`); the special
  rule governs. For individuals the two coincide (`art4_individual_half_eq_art17n3`).
* DL 122/2024 art. 30 n.º 1 speaks of «três mandatos», n.º 2 of «o mandato referido no número anterior» (singular):
  read as the same transitional period. During it the intermediate managers' pay is a percentage of the vogal's base
  pay (80 % / 65 %) instead of the president's (80 % / 70 %): never higher whenever vogal ≤ president
  (`transitional_not_above_permanent`).
* DL 122/2024 art. 26 expired on 2025-12-31 (`art26_expired_at_snapshot`); DL 220/2012 art. 16 n.º 2 never routes
  a case to the AT (`fallback_never_at`).
* DR 2-A/2021 art. 9 n.º 2: the consumer always pays at least half of the price (`consumer_pays_at_least_half`).

## Left out
* DL 3/2010 art. 5 n.º 1 (Banco de Portugal supervises and applies the coimas: competence).
* DL 122/2010 art. 3 n.º 2 (criteria for the number of posts: judgment) and n.º 4 (which posts
  count: the caller gives the number); art. 5 n.º 1 (points to Lei 12-A/2008 art. 104), the right of
  n.º 2 to keep the base pay, and n.º 3 (pay of nurses in «regime de horário acrescido»).
* DL 220/2012 art. 11 n.ºs 1-3 and 6 (who files, analyses and prepares the proposals).
* DL 24/2019 art. 8 n.ºs 2-4 (entities covered, form and value of the copies).
* DL 122/2024 art. 7 n.ºs 5-6 (competences, delegation) and the hearing of other ministers in n.º 2;
  art. 10 n.ºs 1-2 (grade of each post), art. 11 n.ºs 1 and 3 (creation of teams, competences of
  their heads), art. 13 n.º 1 (competence), art. 21 n.º 1 (who prepares and approves the list),
  art. 30 n.º 1 (pay of the board, set in the Estatuto do Gestor Público).
* DL 101/2025 art. 16 n.º 1 (who prepares and approves the list).
* DR 2-A/2021 art. 5 n.º 4 (cooperation between entities), art. 9 n.º 1 (eligible means of payment
  and sellers), n.º 3 (revoked) and n.º 5 (information to consumers).
* Triaged: DL 101/2025 arts. 4, 5 (organisational), 7 (reference-only, the annex).
-/

namespace Law.Acts.Varios.P1879
open Law

/-- `act` is on or before the last day of a period of `n` days counted from `event` (event day not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Calendar months added, day clamped to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` lies in the period that starts on `start` and lasts `months` calendar months. -/
def inMonthsPeriod (start d : Date) (months : Nat) : Bool :=
  decide (start.toDays ≤ d.toDays ∧ d.toDays < (addMonths start months).toDays)

/-! ## DL 3/2010 -/

/-- Operations of art. 3-D n.º 1. -/
inductive FreeOp | photocopyOwnDocs | secondCopyStatement | other
  deriving DecidableEq, Repr

/-- Source: DL 3/2010 [corpo] art. 3-D n.º 1 (vigor 1900-01-01). No fee at all for photocopies of the institution's
documents concerning the consumer, nor for second copies of statements or other documents. -/
def opFeeLawful (op : FreeOp) (fee : Cents) : Bool :=
  match op with
  | .other => true
  | _ => decide (fee ≤ 0)

/-- Source: DL 3/2010 [corpo] art. 3-D n.º 2 (vigor 1900-01-01). Coin-deposit fee at most 2 % of the value
(exact: fee × 100 ≤ 2 × value). -/
def coinDepositFeeLawful (value fee : Cents) : Bool := decide (fee * 100 ≤ value * 2)

/-- Source: DL 3/2010 [corpo] art. 3-D n.º 3 (vigor 1900-01-01). The fee for sending funds to an e-money account
cannot exceed the fee charged for a transfer. -/
def eMoneyFeeLawful (transferFee eMoneyFee : Cents) : Bool := decide (eMoneyFee ≤ transferFee)

/-- A default on an instalment of a credit contract. -/
structure Default where
  contract : Nat
  guarantee : Nat
  date : Date
  deriving DecidableEq, Repr

/-- Source: DL 3/2010 [corpo] art. 3-D n.º 4 (vigor 1900-01-01). Among defaults in the same month on distinct
contracts secured by the same guarantee, only the fee for the first default may be charged. -/
def defaultFeeChargeable (all : List Default) (x : Default) : Bool :=
  !(all.any fun o => o.guarantee == x.guarantee && o.contract != x.contract &&
      o.date.y == x.date.y && o.date.m == x.date.m && decide (o.date.toDays < x.date.toDays))

/-- Two distinct contracts, same guarantee, same month: the later default carries no fee. -/
theorem second_default_free :
    let a : Default := ⟨1, 7, ⟨2025, 3, 2⟩⟩
    let b : Default := ⟨2, 7, ⟨2025, 3, 20⟩⟩
    defaultFeeChargeable [a, b] a = true ∧ defaultFeeChargeable [a, b] b = false := by decide

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

inductive Culpa | dolo | negligencia | tentativa
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). General minimum and maximum coima for natural
persons: 3,74 € and 3 740,98 €. -/
def rgcoMinSingular : Cents := 374
/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). General maximum for natural persons. -/
def rgcoMaxSingular : Cents := 374098
/-- Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). General maximum for legal persons: 44 891,81 €. -/
def rgcoMaxColectiva : Cents := 4489181
/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). Negligence maxima: 1 870,49 € and 22 445,91 €. -/
def rgcoNegMax : Person → Cents
  | .singular => 187049
  | .colectiva => 2244591

/-- Source: DL 3/2010 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Full frame by reference to DL 433/82 art. 17
n.os 1-2 (minimum of n.º 1 used for both persons). -/
def frame3_2010 : Person → Cents × Cents
  | .singular => (rgcoMinSingular, rgcoMaxSingular)
  | .colectiva => (rgcoMinSingular, rgcoMaxColectiva)

/-- Source: DL 3/2010 [corpo] art. 4 n.os 1-2 (vigor 1900-01-01). A coima for a breach of arts. 2-3-D is lawful iff
within the frame; in attempt or negligence both limits are halved (compared exactly). -/
def coima3_2010Lawful (p : Person) (c : Culpa) (coima : Cents) : Bool :=
  let (lo, hi) := frame3_2010 p
  match c with
  | .dolo => decide (lo ≤ coima ∧ coima ≤ hi)
  | _ => decide (lo ≤ 2 * coima ∧ 2 * coima ≤ hi)

theorem art4_individual_half_eq_art17n3 :
    coima3_2010Lawful .singular .negligencia (rgcoNegMax .singular) = true ∧
    coima3_2010Lawful .singular .negligencia (rgcoNegMax .singular + 1) = false := by decide

/-- The art. 17 n.º 3 negligence maximum for legal persons is half a cent above the DL 3/2010 halved maximum. -/
theorem art4_collective_half_vs_art17n3 :
    coima3_2010Lawful .colectiva .negligencia (rgcoNegMax .colectiva) = false ∧
    coima3_2010Lawful .colectiva .negligencia (rgcoNegMax .colectiva - 1) = true := by decide

/-- Attempt and negligence allow coimas below the intentional minimum (half of 3,74 € rounded up to 1,87 €). -/
theorem negligence_below_intentional_min :
    coima3_2010Lawful .singular .negligencia 187 = true ∧ coima3_2010Lawful .singular .dolo 187 = false := by
  decide

inductive Beneficiary | estado | fundoGarantiaDepositos
  deriving DecidableEq, Repr

/-- Source: DL 3/2010 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The coima proceeds go wholly to the State, or wholly
to the Fundo de Garantia de Depósitos when a credit institution is condemned. (N.º 1: Banco de Portugal supervises,
instructs and applies the coimas.) -/
def coimaBeneficiary (condemnedIsCreditInstitution : Bool) : Beneficiary :=
  if condemnedIsCreditInstitution then .fundoGarantiaDepositos else .estado

/-! ## DL 122/2010 -/

/-- Source: DL 122/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Enfermeiro principal posts must be between 10 %
and 25 % of the total number of nurses the service needs (n.º 4: subsisting categories in management functions
count). -/
def principalShareOk (principal total : Nat) : Bool :=
  decide (10 * total ≤ 100 * principal ∧ 100 * principal ≤ 25 * total)

/-- Source: DL 122/2010 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Above 20 % requires a reasoned proposal and a
favourable prior opinion of the Finance, Public Administration and Health ministers. -/
def needsGovOpinion (principal total : Nat) : Bool := decide (100 * principal > 20 * total)

/-- Source: DL 122/2010 [decreto] art. 3 n.os 1 e 3 (vigor 1900-01-01). The staff map is valid iff within the n.º 1
band and, above 20 %, backed by a reasoned proposal and favourable opinion. -/
def staffMapValid (principal total : Nat) (reasonedProposal favourableOpinion : Bool) : Bool :=
  principalShareOk principal total &&
    (!needsGovOpinion principal total || (reasonedProposal && favourableOpinion))

/-- With 1-3 nurses no whole number of principal posts satisfies n.º 1. Not a finding: the category
no longer exists (see the header notes). -/
theorem art3_unsatisfiable_small (t : Nat) (ht : 1 ≤ t ∧ t ≤ 3) (p : Nat) : principalShareOk p t = false := by
  simp only [principalShareOk, decide_eq_false_iff_not]; omega

/-- With 4 nurses the only admissible count needs the governmental opinion. Not a finding (see the
header notes). -/
theorem art3_four_needs_opinion (p : Nat) (h : principalShareOk p 4 = true) : needsGovOpinion p 4 = true := by
  simp only [principalShareOk, needsGovOpinion, decide_eq_true_eq] at *; omega

/-- From 5 nurses on, some count is admissible without the governmental opinion. -/
theorem art3_feasible_from_five (t : Nat) (ht : 5 ≤ t) :
    ∃ p, principalShareOk p t = true ∧ needsGovOpinion p t = false := by
  refine ⟨t / 5, ?_, ?_⟩ <;> simp only [principalShareOk, needsGovOpinion, decide_eq_true_eq,
    decide_eq_false_iff_not] <;> omega

/-- Situation of a nurse before transition (DL 122/2010 art. 5 n.º 2). -/
inductive NurseCat
  | enfermeiro (escalao : Nat)
  | graduado (escalao : Nat) (positiveEval : Bool) (inEscalao1Since2004 : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 122/2010 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Date of repositioning in the first remuneration
position: a) 2011-01-01 graduados (escalão 1) with positive evaluation in escalão 1 at least since 2004; b) 2012-01-01
other graduados with positive evaluation; c) 2013-01-01 enfermeiros in escalões 1-2 and the remaining graduados.
`none`: outside n.º 2 (general art. 104 Lei 12-A/2008 repositioning, n.º 1). -/
def repositionDate : NurseCat → Option Date
  | .enfermeiro e => if e = 1 ∨ e = 2 then some ⟨2013, 1, 1⟩ else none
  | .graduado e pos since2004 =>
    if e = 1 then
      if pos && since2004 then some ⟨2011, 1, 1⟩
      else if pos then some ⟨2012, 1, 1⟩
      else some ⟨2013, 1, 1⟩
    else none

/-! ## DL 220/2012 -/

/-- Source: DL 220/2012 [corpo] art. 11 n.os 4-5 (vigor 1900-01-01). APA must communicate the conclusion of the
analysis within 120 days; the period is suspended while a request for further elements is pending (`suspendedDays`). -/
def clpAnalysisInTime (start communicated : Date) (suspendedDays : Nat) : Bool :=
  withinDays start communicated (120 + suspendedDays)

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 220/2012 [corpo] art. 14 n.os 1-3 (vigor 1900-01-01). Environmental offences: n.º 1 a)-q) very
serious, n.º 2 a)-d) serious, n.º 3 a)-f) minor (alínea index from 1); `none` for a non-existent alínea. -/
def clpSeverity (numero alinea : Nat) : Option Severity :=
  match numero with
  | 1 => if 1 ≤ alinea ∧ alinea ≤ 17 then some .muitoGrave else none
  | 2 => if 1 ≤ alinea ∧ alinea ≤ 4 then some .grave else none
  | 3 => if 1 ≤ alinea ∧ alinea ≤ 6 then some .leve else none
  | _ => none

/-- Source: DL 220/2012 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The conviction may be published for very serious
and serious offences when the concrete coima exceeds half the abstract maximum. -/
def publicityAllowed (s : Severity) (coima abstractMax : Cents) : Bool :=
  s != .leve && decide (2 * coima > abstractMax)

inductive Entity | igamaot | asae | at | other
  deriving DecidableEq, Repr

/-- Source: DL 220/2012 [corpo] art. 16 n.os 1-2 (vigor 2021-07-28). The instructing entity: the entity that issued
the notice if competent (IGAMAOT, ASAE or AT); otherwise IGAMAOT for art. 14 offences, ASAE for art. 15 offences. -/
def instructor (autuante : Entity) (autuanteCompetent : Bool) (isArt14 : Bool) : Entity :=
  if autuanteCompetent && autuante != .other then autuante
  else if isArt14 then .igamaot else .asae

/-- Who decides the coima (art. 16 n.º 3): the head of the instructing entity. -/
inductive Decider | inspetorGeralIGAMAOT | inspetorGeralASAE | diretorGeralAT | none
  deriving DecidableEq, Repr

/-- Source: DL 220/2012 [corpo] art. 16 n.º 3 (vigor 2021-07-28). Coima applied by the inspector-general of IGAMAOT
or ASAE or the director-general of the AT, according to who instructed. -/
def decider : Entity → Decider
  | .igamaot => .inspetorGeralIGAMAOT
  | .asae => .inspetorGeralASAE
  | .at => .diretorGeralAT
  | .other => .none

inductive Regime | lei50_2006 | rjce
  deriving DecidableEq, Repr

/-- Source: DL 220/2012 [corpo] art. 16 n.os 4-5 (vigor 2021-07-28). Accessory sanctions and distribution of proceeds
follow Lei 50/2006 for environmental offences (art. 14) and the RJCE for economic ones. -/
def regime (isArt14 : Bool) : Regime := if isArt14 then .lei50_2006 else .rjce

theorem fallback_never_at (a : Entity) (b : Bool) : instructor a false b ≠ .at := by
  cases b <;> simp [instructor]

theorem every_case_has_decider (a : Entity) (c b : Bool) : decider (instructor a c b) ≠ .none := by
  cases a <;> cases c <;> cases b <;> decide

/-! ## DL 24/2019 -/

/-- Source: DL 24/2019 [corpo] art. 8 n.os 1, 5 (vigor 2024-01-04). Emoluments (RERN) are due for supplying the
copies listed in n.º 1 a)-n) (index 1-14), except alíneas g) (7) and h) (8). -/
def emolumentDue (alinea : Nat) : Bool := decide (1 ≤ alinea ∧ alinea ≤ 14 ∧ alinea ≠ 7 ∧ alinea ≠ 8)

/-- Source: DL 24/2019 [corpo] art. 8 n.os 5-6 (vigor 2024-01-04). The pre-operation certificate (alínea i), 9) is
also free for the authorities supervising the cross-border operation. -/
def emolumentDueFor (alinea : Nat) (requesterIsSupervisingAuthority : Bool) : Bool :=
  emolumentDue alinea && !(alinea = 9 && requesterIsSupervisingAuthority)

/-! ## DL 122/2024 (Agência para o Clima) -/

inductive Proposer | ambiente | financas
  deriving DecidableEq, Repr

/-- Source: DL 122/2024 [decreto] art. 7 n.os 1-3 (vigor 1900-01-01). The board has four members (president,
vice-president, two vogais), three proposed by the environment minister and one by the finance minister. -/
def boardCompositionOk (proposers : List Proposer) : Bool :=
  proposers.length == 4 && proposers.count .ambiente == 3 && proposers.count .financas == 1

/-- Source: DL 122/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Eligibility: at least a licenciatura plus the
judgement criteria (idoneidade, mérito, competências, experiência de gestão, sentido de interesse público). -/
def boardMemberEligible (hasLicenciatura judgementCriteriaMet : Bool) : Bool :=
  hasLicenciatura && judgementCriteriaMet

/-- Source: DL 122/2024 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Mandates last three years. -/
def mandateEnd (start : Date) : Date := addMonths start 36

inductive Manager | diretorDepartamento | coordenadorUnidade | chefeEquipa
  deriving DecidableEq, Repr

/-- Source: DL 122/2024 [decreto] art. 10 n.º 3 (vigor 2025-03-29). Base pay of intermediate managers as % of the
president's base pay: department director 80 %, unit coordinator 70 %. -/
def permanentPct : Manager → Nat
  | .diretorDepartamento => 80
  | .coordenadorUnidade => 70
  | .chefeEquipa => 70

/-- Source: DL 122/2024 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Multidisciplinary team heads are paid as
2nd-grade intermediate managers (base pay and representation expenses). -/
def payGrade : Manager → Manager
  | .chefeEquipa => .coordenadorUnidade
  | m => m

/-- Source: DL 122/2024 [decreto] art. 10 n.os 3-4 (vigor 2025-03-29). Permanent regime: base pay (exact, ×100) is
the percentage of the president's base pay; representation expenses the same percentage of the vogal's. -/
def permanentPay (m : Manager) (presidentBase vogalRep : Cents) : Int × Int :=
  let p := (permanentPct (payGrade m) : Int)
  (p * presidentBase, p * vogalRep)

/-- Source: DL 122/2024 [decreto] art. 30 n.os 2-3 (vigor 2026-11-03). Transitional regime (the three mandates of
n.º 1): base pay as % of the vogal's base pay, director 80 %, coordinator 65 %; representation as % of the vogal's. -/
def transitionalPct : Manager → Nat
  | .diretorDepartamento => 80
  | _ => 65

/-- Source: DL 122/2024 [decreto] art. 30 n.os 2-3 (vigor 2026-11-03). Transitional pay (exact, ×100). -/
def transitionalPay (m : Manager) (vogalBase vogalRep : Cents) : Int × Int :=
  let p := (transitionalPct (payGrade m) : Int)
  (p * vogalBase, p * vogalRep)

theorem transitional_not_above_permanent (m : Manager) (pb vb vr : Cents) (h0 : 0 ≤ vb) (h : vb ≤ pb) :
    (transitionalPay m vb vr).1 ≤ (permanentPay m pb vr).1 := by
  unfold Cents at *
  cases m <;> simp [transitionalPay, permanentPay, transitionalPct, permanentPct, payGrade] <;> omega

/-- Source: DL 122/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). ApC may decide not to recover amounts unduly
paid when the amount is at most 100 € per beneficiary and per aid request or application. -/
def mayWaiveRecovery (amountPerBeneficiaryAndRequest : Cents) : Bool := decide (amountPerBeneficiaryAndRequest ≤ 10000)

/-- Publication date of DL 122/2024 (DR n.º 253/2024, 2024-12-31). -/
def dl122_2024Publication : Date := ⟨2024, 12, 31⟩

/-- Source: DL 122/2024 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication. -/
def dl122_2024Entry : Date := dl122_2024Publication.addDays 1

/-- Source: DL 122/2024 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The nominative list is notified and published
within 20 days of publication of the decree-law. -/
def nominativeList122InTime (done : Date) : Bool := withinDays dl122_2024Publication done 20

/-- Source: DL 122/2024 [decreto] art. 26 (vigor 2025-03-29). Information-system procurement for ApC may use
negotiation procedures during one year from entry into force (EU thresholds unaffected). -/
def negotiation122Allowed (d : Date) : Bool := inMonthsPeriod dl122_2024Entry d 12

theorem art26_window :
    negotiation122Allowed ⟨2025, 12, 31⟩ = true ∧ negotiation122Allowed ⟨2026, 1, 1⟩ = false := by decide

theorem art26_expired_at_snapshot : negotiation122Allowed snapshot = false := by decide

/-! ## DL 101/2025 (DGEPA) -/

/-- Publication date of DL 101/2025 (DR n.º 172/2025, 2025-09-08). -/
def dl101_2025Publication : Date := ⟨2025, 9, 8⟩

/-- Source: DL 101/2025 [decreto] art. 21 (vigor 1900-01-01). Entry into force on the first day of the month after
publication. -/
def dl101_2025Entry : Date :=
  if dl101_2025Publication.m = 12 then ⟨dl101_2025Publication.y + 1, 1, 1⟩
  else ⟨dl101_2025Publication.y, dl101_2025Publication.m + 1, 1⟩

/-- Source: DL 101/2025 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The nominative list is notified and published
within at most 40 days from entry into force. -/
def nominativeList101InTime (done : Date) : Bool := withinDays dl101_2025Entry done 40

theorem art16_last_day :
    nominativeList101InTime ⟨2025, 11, 10⟩ = true ∧ nominativeList101InTime ⟨2025, 11, 11⟩ = false := by decide

/-- Source: DL 101/2025 [decreto] art. 18 (vigor 1900-01-01). Information-system procurement for the DGEPA, in
articulation with AGSE, may use negotiation procedures during 24 months from entry into force. -/
def negotiation101Allowed (d : Date) (articulatedWithAGSE : Bool) : Bool :=
  articulatedWithAGSE && inMonthsPeriod dl101_2025Entry d 24

theorem art18_window :
    negotiation101Allowed ⟨2027, 9, 30⟩ true = true ∧ negotiation101Allowed ⟨2027, 10, 1⟩ true = false := by decide

/-! ## DR 2-A/2021 (IVAucher) -/

/-- Source: DR 2-A/2021 [decreto] art. 5 n.º 1 (vigor 2021-09-09). Eligible: natural persons who adhere (accepting
the terms) and allow their NIF to be communicated for association of payment cards. -/
def ivaucherEligible (naturalPerson adhered nifShared : Bool) : Bool := naturalPerson && adhered && nifShared

/-- Source: DR 2-A/2021 [decreto] art. 5 n.º 3 (vigor 2021-09-09). Last day for classifying invoices (n.º 2): day 24
of the month after the last month of the accumulation phase (`lastY`, `lastM`). -/
def classificationDeadline (lastY lastM : Nat) : Date :=
  if lastM = 12 then ⟨lastY + 1, 1, 24⟩ else ⟨lastY, lastM + 1, 24⟩

/-- Source: DR 2-A/2021 [decreto] art. 5 n.os 2-3 (vigor 2021-09-09). An invoice counts for a consumer who is a VAT
or IRS category B taxpayer only if classified as outside the professional activity by the deadline. -/
def invoiceCounts (professionalTaxpayer : Bool) (classifiedOn : Option Date) (lastY lastM : Nat) : Bool :=
  if !professionalTaxpayer then true
  else match classifiedOn with
    | none => false
    | some d => decide (d ≤ classificationDeadline lastY lastM)

/-- Source: DR 2-A/2021 [decreto] art. 9 n.º 2 (vigor 2021-09-09). Part of the price borne by the benefit: 50 % of
the value, capped at the available benefit (art. 7). -/
def benefitUsed (price available : Cents) : Cents := min (price / 2) (max available 0)

theorem consumer_pays_at_least_half (price available : Cents) :
    2 * (price - benefitUsed price available) ≥ price := by
  unfold Cents at *
  simp only [benefitUsed]; omega

/-- Business day: Monday-Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (d : Date) : Bool := decide (Date.weekday d < 5) && !holiday d

/-- Number of business days in (from, to]. -/
def businessDaysAfter (holiday : Date → Bool) (fromD toD : Date) : Nat :=
  ((List.range (toD.toDays - fromD.toDays)).filter
    (fun k => isBusinessDay holiday (fromD.addDays (k + 1)))).length

/-- Source: DR 2-A/2021 [decreto] art. 9 n.º 4 (vigor 2021-09-09). Refund to the bank account within two business
days after the payment. -/
def refundInTime (holiday : Date → Bool) (paid refunded : Date) : Bool :=
  decide (paid.toDays ≤ refunded.toDays) && decide (businessDaysAfter holiday paid refunded ≤ 2)

/-- A Friday payment may be refunded on the following Tuesday (weekend not counted), not on Wednesday. -/
theorem refund_friday :
    refundInTime (fun _ => false) ⟨2021, 6, 4⟩ ⟨2021, 6, 8⟩ = true ∧
    refundInTime (fun _ => false) ⟨2021, 6, 4⟩ ⟨2021, 6, 9⟩ = false := by decide

/-! ## DRR 21/1987/M -/

/-- Source: DRR 21/1987/M [anexo] art. 5 (vigor 1900-01-01). The authorisation is due within 30 days of delivery of
the request to the concessionaire, extendable by an equal period when clarifications, documents, formalities or
hearings of other entities were requested. -/
def drr21Deadline (delivered : Date) (extensionGround : Bool) : Date :=
  delivered.addDays (if extensionGround then 60 else 30)

end Law.Acts.Varios.P1879
