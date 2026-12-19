import Law.Common

/-!
# Varios batch 1970: Supreme Court staff transition, sugar labelling, social protection of workers, public-utility
# status, water-user associations, a State capital fund, Ministry of Justice organics, IAPMEI

## Articles formalized
* DL 74/2002 art. 20 (automatic transition of staff provided at entry into force; option for staff in functions at
  publication; 60-day request window from entry into force; no reduction of pay level).
* DL 290/2003 art. 4 (reserved "branco" qualifier: colour ≤ 25 ICUMSA, conductivity ash ≤ 0,1 %; glucose-fructose
  naming above 5 % fructose on dry matter; mandatory "cristalizado"; net quantity exemption below 20 g; dry matter and
  invert sugar content on the label of liquid sugars), art. 7 (accessory sanctions, b) to f) at most two years from
  the final decision).
* DL 117/2006 art. 10 (who may ask for (re)assessment; 180 days after publication, 2006-06-20).
* DL 391/2007 [anexo] art. 4 (when a declaration of public utility may be made: at once, or after three years, with
  the two waivers), art. 12 (6-month and 3-month reporting deadlines; secondary economic activity duties), art. 13
  (cessation grounds, prior procedure for b) and c), one-year bar on recovery after b)).
* DL 348/2007 art. 7 (membership; one third of the governing bodies appointed by public bodies incl. the president;
  veto on art. 8 n.º 2 a), c), d), e); extraordinary members ≤ 20 % of votes), art. 8 (odd collegial organs, reserved
  powers of the general assembly, exoneration of liability), art. 19 (extinction causes; 30-day window for b), c)).
* DL 42/2010 art. 4 (initial capital: 124 M USD converted, rounded up to a multiple of 1000 €; 10 % paid within five
  days; remainder by end of year 20; units of 1000 €; transferees), art. 8 (management regulation within 60 days),
  art. 9 (24-year duration, extendable by the participants).
* DL 123/2011 art. 27 (organic diplomas within 60 days; old rules apply until they enter into force).
* DL 266/2012 art. 3 n.º 2 b) (IAPMEI scope for national investment projects: < 25 M €, unless promoted by a company
  with consolidated turnover > 75 M € or a non-business entity with budget > 40 M €).

## Modelling choices and readings
* Day deadlines are calendar days from the trigger excluded (`Date.addDays`); months and years are added on the
  calendar label (`plusMonths`, `plusYears`, compared by `Date.key`; 29 February / day-31 edges not treated).
  The entry-into-force dates of DL 74/2002, DL 42/2010 and DL 123/2011 are parameters (not read here).
* DL 290/2003: percentages in milli-percent (`Rate`), so 0,1 % = 100 and 5 % = 5000; colour in ICUMSA units.
* DL 42/2010 art. 4 n.º 1: the Banco de Portugal reference rate is taken as USD per EUR times 10 000 (`r`), so the exact
  value is 124 000 000 × 10 000 / r €. "arredondado ao múltiplo de (euro) 1000 imediatamente superior" is read as the
  ceiling (an exact multiple stays); the strict reading (always the next multiple) differs only when the value is an
  exact multiple of 1000 € (`capital_readings_differ_only_on_multiples`).
* DL 348/2007 art. 7 n.º 2: the one-third share is read per collegial organ, rounded up (the president, which it must
  include, makes the share at least one); `assembly_elects_majority` shows the assembly then still elects a majority
  of every odd organ of at least three, consistent with art. 8 n.º 2 b).
* Judgment inputs kept as `Bool`: "manifesta relevância social", "violação séria ou reiterada", the art. 416.º CA
  purposes, "gravidade e culpa" for accessory sanctions, "efectivo e relevante funcionamento".

## Findings
1. DL 391/2007 [anexo] art. 13 n.º 4: «As pessoas colectivas que tiverem sido objecto da decisão prevista na alínea b)
   do n.º 1 poderão recuperar ... mas não antes de decorrido um ano». The one-year bar applies only to cessation for
   no longer meeting the requirements (b)); cessation for «violação séria ou reiterada dos deveres» (c)), the graver
   ground, carries no waiting period, and art. 4 imposes none on an entity that already has three years of functioning.
   `violation_recovers_sooner`. Depends on reading n.º 4 as the only waiting period (the declaration remains
   discretionary, "podem ser declaradas", so the authority may still refuse).

## Notes (not findings)
* DL 74/2002 art. 20: n.º 1 uses the date of entry into force, n.º 2 the date of publication; staff in functions at
  publication who left before entry into force may still opt. Harmless drafting difference.
* DL 42/2010 art. 4 n.º 3: the 10 % first tranche is a multiple of 100 € but not always a whole number of 1000 € units
  (`first_tranche_not_whole_units`, hypothetical rate). The remainder deadline (end of year 20) lies inside the 24-year
  life of art. 9 (`remainder_deadline_within_life`).
* DL 290/2003 art. 7: art. 6 (vigor 2021-07-28) now punishes under the RJCE; art. 7 is encoded as written.
* DL 42/2010 art. 8 n.º 1 and n.º 2 are run together in the DB text (missing line break): DB artefact.

## Left out
Pure organic articles of DL 123/2011 (arts. 8 to 12, 19) and the mission list of DL 266/2012 art. 3 except n.º 2 b)
(no decidable condition); DL 117/2006 art. 10 n.º 3 (who pays, points to art. 7).
-/

namespace Law.Acts.Varios.P1970

open Law

/-! ## Calendar helpers -/

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Same calendar label `k` months later (day not clamped). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  let t := d.m - 1 + k
  ⟨d.y + t / 12, t % 12 + 1, d.d⟩

/-- `a` is on or before `b`. -/
def onOrBefore (a b : Date) : Bool := decide (a ≤ b)

/-! ## DL 74/2002 art. 20 -/

/-- Situation of a staff member of the Supremo Tribunal de Justiça. -/
structure StjStaff where
  providedAtEntryIntoForce : Bool   -- n.º 1: "provido no Supremo Tribunal de Justiça" at entry into force
  inFunctionsAtPublication : Bool   -- n.º 2: "a exercer funções" at the date of publication
  opted : Bool                      -- n.º 2: chose the transition
  requestDate : Date                -- n.º 3: date of the request
  deriving Repr

/-- Source: DL 74/2002 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The request must be made "no prazo de 60 dias a
contar da data da entrada em vigor": timely iff on or before entry into force + 60 days. -/
def stjRequestTimely (entryIntoForce request : Date) : Bool :=
  onOrBefore entryIntoForce request && onOrBefore request (entryIntoForce.addDays 60)

/-- Source: DL 74/2002 [decreto] art. 20 n.º 1 a 3 (vigor 1900-01-01). Transition to the new staff table: automatic for
staff provided at entry into force (n.º 1); by timely option for staff exercising functions at publication (n.º 2, 3);
same career, category and step in both cases. -/
def stjTransits (entryIntoForce : Date) (s : StjStaff) : Bool :=
  s.providedAtEntryIntoForce ||
    (s.inFunctionsAtPublication && s.opted && stjRequestTimely entryIntoForce s.requestDate)

/-- Source: DL 74/2002 [decreto] art. 20 n.º 4 (vigor 1900-01-01). No decrease of the current pay level: the pay level
after applying the diploma is lawful iff it is not below the previous one. -/
def stjPayLawful (before after : Nat) : Bool := before ≤ after

/-- Provided staff transit whatever they do; option-only staff lose the transition if they ask late. -/
theorem stj_late_option_fails (e : Date) (s : StjStaff) (hp : s.providedAtEntryIntoForce = false)
    (hl : stjRequestTimely e s.requestDate = false) : stjTransits e s = false := by
  simp [stjTransits, hp, hl]

/-! ## DL 290/2003 art. 4 and art. 7 -/

/-- Products of parte A, n.os 4 to 6 of anexo I, for the "branco" qualifier. -/
inductive LiquidSugar
  | liquid          -- açúcar líquido
  | liquidInvert    -- açúcar líquido invertido
  | invertSyrup     -- xarope de açúcar invertido
  deriving DecidableEq, Repr

/-- Source: DL 290/2003 [decreto] art. 4 6) (vigor 1900-01-01). "Branco" is reserved: liquid sugar with solution colour
≤ 25 ICUMSA units (a)); liquid invert sugar and invert sugar syrup with conductivity ash ≤ 0,1 % (milli-percent, 100)
and colour ≤ 25 ICUMSA (b)). -/
def mayUseBranco (p : LiquidSugar) (icumsa : Nat) (ashMilliPct : Rate) : Bool :=
  match p with
  | .liquid => icumsa ≤ 25
  | .liquidInvert | .invertSyrup => decide (ashMilliPct ≤ 100) && icumsa ≤ 25

/-- Source: DL 290/2003 [decreto] art. 4 5) e 7) (vigor 1900-01-01). Mandatory label mentions for liquid sugars: dry
matter and invert sugar content for all three (5)); "cristalizado" for invert sugar syrups whose solution contains
crystals (7)). Returns (dry matter + invert content required, "cristalizado" required). -/
def liquidMentions (p : LiquidSugar) (hasCrystals : Bool) : Bool × Bool :=
  (true, p == .invertSyrup && hasCrystals)

/-- Names under art. 4 8). -/
inductive GlucoseName
  | asIs                 -- the ordinary glucose syrup denomination
  | glucoseFructose      -- "xarope de glucose-frutose" (glucose the larger component)
  | fructoseGlucose      -- "xarope de frutose-glucose" (fructose the larger component)
  deriving DecidableEq, Repr

/-- Source: DL 290/2003 [decreto] art. 4 8) (vigor 1900-01-01). Glucose syrup (or dehydrated) with fructose above 5 %
of dry matter (milli-percent, 5000) is labelled glucose-fructose or fructose-glucose, naming first the larger
component. -/
def glucoseSyrupName (fructoseMilliPct glucoseMilliPct : Rate) : GlucoseName :=
  if fructoseMilliPct > 5000 then
    if fructoseMilliPct > glucoseMilliPct then .fructoseGlucose else .glucoseFructose
  else .asIs

/-- Source: DL 290/2003 [decreto] art. 4 9) (vigor 1900-01-01). Pre-packed products under 20 g need not show net
quantity. -/
def netQuantityRequired (grams : Nat) : Bool := !(grams < 20)

/-- Accessory sanctions of art. 7 n.º 1. -/
inductive Acessoria290
  | a_perda | b_interdicao | c_subsidio | d_feiras | e_encerramento | f_suspensao
  deriving DecidableEq, Repr

/-- Source: DL 290/2003 [decreto] art. 7 n.º 1 e 2 (vigor 1900-01-01). Accessory sanctions may be applied cumulatively
with the coima according to gravity and fault (judgment input); those of b) to f) last at most two years from the
final decision ("trânsito em julgado"). Returns the latest end date, or `none` for a) (no time limit). -/
def acessoriaMaxEnd (s : Acessoria290) (finalDecision : Date) : Option Date :=
  match s with
  | .a_perda => none
  | _ => some (plusYears finalDecision 2)

/-- Source: DL 290/2003 [decreto] art. 7 n.º 1 e 2 (vigor 1900-01-01). An accessory sanction is lawful iff gravity and
fault justify it and, for b) to f), it ends no later than two years after the final decision. -/
def acessoriaLawful (s : Acessoria290) (justified : Bool) (finalDecision endDate : Date) : Bool :=
  justified &&
    match acessoriaMaxEnd s finalDecision with
    | none => true
    | some m => onOrBefore endDate m

/-- The glucose-fructose renaming has a cliff at exactly 5 %: 5 % keeps the plain name, 5,001 % does not. -/
theorem glucose_cliff : glucoseSyrupName 5000 95000 = .asIs ∧ glucoseSyrupName 5001 94999 = .glucoseFructose := by
  decide

/-- Invert products need both conditions; liquid sugar only the colour one. -/
theorem branco_invert_stricter (c : Nat) (a : Rate) :
    mayUseBranco .liquidInvert c a = true → mayUseBranco .liquid c a = true := by
  simp [mayUseBranco]

/-! ## DL 117/2006 art. 10 -/

/-- Source: DL 117/2006 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Workers within the personal scope may ask for
(re)assessment if their right to protection in sickness, occupational disease or maternity was not recognised, or their
benefit was set below the amount resulting from the new regime. -/
def mayRequestReassessment (inScope rightRecognised : Bool) (paid newRegime : Nat) : Bool :=
  inScope && (!rightRecognised || paid < newRegime)

/-- Source: DL 117/2006 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Publication date of DL 117/2006 (DR n.º 117/2006,
Série I-A de 2006-06-20, as given by the DB header). -/
def pub117 : Date := ⟨2006, 6, 20⟩

/-- Source: DL 117/2006 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Requests are filed "no prazo de 180 dias após a
publicação": timely iff on or before publication + 180 days. -/
def reassessmentTimely (request : Date) : Bool := onOrBefore request (pub117.addDays 180)

/-- The window closes on 2006-12-17. -/
theorem reassessment_last_day : pub117.addDays 180 = ⟨2006, 12, 17⟩ := by decide +kernel

/-! ## DL 391/2007 [anexo] arts. 4, 12, 13 -/

/-- Source: DL 391/2007 [anexo] art. 4 n.º 1 a 3 (vigor 1900-01-01). An association or foundation may be declared of
public utility right after constitution if it pursues a purpose of art. 416.º of the Código Administrativo (n.º 1);
otherwise only after three years of effective and relevant functioning (n.º 2), unless it acts at national level or
shows manifest social relevance (n.º 3). `yearsFunctioning` counts effective and relevant functioning. -/
def mayBeDeclaredNow (art416Purpose : Bool) (yearsFunctioning : Nat) (nationalScope manifestRelevance : Bool) : Bool :=
  art416Purpose || 3 ≤ yearsFunctioning || nationalScope || manifestRelevance

/-- Source: DL 391/2007 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). Activity report and accounts of the previous year
are sent "no prazo de seis meses após a sua aprovação". -/
def reportTimely (approval sent : Date) : Bool := onOrBefore sent (plusMonths approval 6)

/-- Source: DL 391/2007 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). Any change of statutes is communicated "no prazo de
três meses após a sua efectivação". -/
def statuteChangeTimely (effective sent : Date) : Bool := onOrBefore sent (plusMonths effective 3)

/-- Source: DL 391/2007 [anexo] art. 12 n.º 2 (vigor 1900-01-01). An entity with secondary (e.g. economic) activities
complies iff it does not use the status to reduce others' competitiveness (a)) and, where applicable, separates the
costs and revenues of the non-covered activities in its accounts (b)). -/
def secondaryActivityCompliant (hasSecondary usesStatusAgainstCompetitors separatesAccounts : Bool) : Bool :=
  !hasSecondary || (!usesStatusAgainstCompetitors && separatesAccounts)

/-- Grounds of cessation of art. 13 n.º 1. -/
inductive Cessacao
  | a_extinction        -- extinção da pessoa colectiva
  | b_conditionsLost    -- deixou de se verificar algum pressuposto
  | c_seriousViolation  -- violação séria ou reiterada dos deveres
  deriving DecidableEq, Repr

/-- Source: DL 391/2007 [anexo] art. 13 n.º 2 e 3 (vigor 1900-01-01). Cessation under b) and c) must be preceded by an
investigative procedure, and is open to appeal; a) operates by itself. -/
def needsProcedure : Cessacao → Bool
  | .a_extinction => false
  | _ => true

/-- Source: DL 391/2007 [anexo] art. 13 n.º 1 e 2 (vigor 1900-01-01). Cessation is lawful iff the ground is established
and, for b) and c), a prior procedure demonstrated it ("violação séria ou reiterada" is a judgment input folded into
`groundEstablished`). -/
def cessationLawful (g : Cessacao) (groundEstablished procedureHeld : Bool) : Bool :=
  groundEstablished && (!needsProcedure g || procedureHeld)

/-- Source: DL 391/2007 [anexo] art. 13 n.º 4 (vigor 1900-01-01). After cessation under b), the status may be recovered
once the requirements are met again, "mas não antes de decorrido um ano sobre a decisão". No bar is stated for other
grounds. -/
def earliestRecovery (g : Cessacao) (decision : Date) : Date :=
  match g with
  | .b_conditionsLost => plusYears decision 1
  | _ => decision

/-- Finding: the graver ground (serious violation of duties) allows recovery earlier than mere loss of conditions. -/
theorem violation_recovers_sooner (d : Date) :
    (earliestRecovery .c_seriousViolation d).key < (earliestRecovery .b_conditionsLost d).key := by
  simp [earliestRecovery, plusYears, Date.key]

/-- The three-year bar disappears with any waiver. -/
theorem waiver_removes_wait (p : Bool) (y : Nat) (r : Bool) :
    mayBeDeclaredNow p y true r = true ∧ mayBeDeclaredNow p y r true = true := by
  simp [mayBeDeclaredNow]

/-! ## DL 348/2007 arts. 7, 8, 19 -/

/-- Source: DL 348/2007 [corpo] art. 7 n.º 1 e 5 (vigor 1900-01-01). Only users of the public water domain (by title or
by law) may be ordinary members; owners of adjoining land who are not users may be extraordinary members if their
participation increases the association's capacity (judgment input). -/
def mayBeMember (isUser extraordinary adjoiningOwner helpsCapacity : Bool) : Bool :=
  if extraordinary then adjoiningOwner && !isUser && helpsCapacity else isUser

/-- Source: DL 348/2007 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Extraordinary members have no vote or votes limited
globally to 20 % of the total: lawful iff 5 × extraordinary votes ≤ total votes. -/
def extraordinaryVotesLawful (extraVotes totalVotes : Nat) : Bool := 5 * extraVotes ≤ totalVotes

/-- Source: DL 348/2007 [corpo] art. 7 n.º 2 (vigor 1900-01-01). When public-law legal persons are members they appoint
one third of the members of the governing bodies, including the president (read per organ, rounded up). -/
def publicAppointees (n : Nat) : Nat := (n + 2) / 3

/-- Source: DL 348/2007 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Matters of art. 8 n.º 2 subject to the public veto:
a), c), d), e). -/
def publicVeto (alinea : Char) : Bool := alinea ∈ ['a', 'c', 'd', 'e']

/-- Source: DL 348/2007 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Administration and supervisory organs are collegial with
an odd number of members, one of them president. -/
def organLawful (members : Nat) : Bool := members % 2 == 1 && 3 ≤ members

/-- Source: DL 348/2007 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Matters reserved to the general assembly, a) to g). -/
def assemblyReserved (alinea : Char) : Bool := alinea ∈ ['a', 'b', 'c', 'd', 'e', 'f', 'g']

/-- Source: DL 348/2007 [corpo] art. 8 n.º 3 e 4 (vigor 1900-01-01). A member of the governing bodies is exonerated from
liability for a deliberation if (besides the general law) he took no part and disapproved it by a statement in the
minutes of the next session he attended (a)), or voted against and had it recorded (b)). -/
def exonerated (generalLaw tookPart disapprovedInNextMinutes votedAgainst recorded : Bool) : Bool :=
  generalLaw || (!tookPart && disapprovedInNextMinutes) || (votedAgainst && recorded)

/-- Every veto matter is a reserved assembly matter. -/
theorem veto_within_reserved (c : Char) : publicVeto c = true → assemblyReserved c = true := by
  intro h; simp [publicVeto] at h; rcases h with h | h | h | h <;> subst h <;> decide

/-- With the public third (rounded up), the assembly still elects a strict majority of any lawful (odd, ≥ 3) organ, as
art. 8 n.º 2 b) requires; and the public share is at least one, so it can include the president. -/
theorem assembly_elects_majority (n : Nat) (h : organLawful n = true) :
    2 * (n - publicAppointees n) > n ∧ 1 ≤ publicAppointees n := by
  simp [organLawful, publicAppointees] at *; omega

/-- Causes of extinction of art. 19 n.º 1. -/
inductive Extincao
  | a_deliberation | b_termExpired | c_statutoryCause | d_insolvency
  deriving DecidableEq, Repr

/-- Source: DL 348/2007 [corpo] art. 19 n.º 1, 3 e 4 (vigor 1900-01-01). Under b) and c) extinction takes effect only if
in the 30 days following the date it should operate the general assembly does not decide to extend the association or
modify its statutes; under d) it follows from the insolvency declaration itself. `rescueDay` is the day (if any) of such
a decision, `dueDay` the day extinction should operate (day numbers). Returns whether extinction takes effect. -/
def extinctionTakesEffect (c : Extincao) (dueDay : Nat) (rescueDay : Option Nat) : Bool :=
  match c with
  | .b_termExpired | .c_statutoryCause =>
      match rescueDay with
      | some r => !(dueDay ≤ r && r ≤ dueDay + 30)
      | none => true
  | _ => true

/-- A rescue decision on day 30 saves the association; on day 31 it is too late. -/
theorem rescue_window (d : Nat) :
    extinctionTakesEffect .b_termExpired d (some (d + 30)) = false ∧
    extinctionTakesEffect .b_termExpired d (some (d + 31)) = true := by
  simp [extinctionTakesEffect]

/-! ## DL 42/2010 arts. 4, 8, 9 -/

/-- Source: DL 42/2010 [corpo] art. 4 n.º 1 e 4 (vigor 2026-03-10). Number of 1000 € participation units of the initial
capital: 124 000 000 USD at `r` (USD per EUR × 10 000) is 124 000 000 × 10 000 / r €, rounded up to a multiple of
1000 €; units = ⌈1 240 000 000 / r⌉. -/
def capitalUnits (r : Nat) : Nat := (1240000000 + r - 1) / r

/-- Source: DL 42/2010 [corpo] art. 4 n.º 1 (vigor 2026-03-10). Initial capital in euros (multiple of 1000 €). -/
def initialCapitalEur (r : Nat) : Nat := 1000 * capitalUnits r

/-- Strict reading of "imediatamente superior": always the next multiple above the exact value. -/
def capitalUnitsStrict (r : Nat) : Nat := 1240000000 / r + 1

/-- Source: DL 42/2010 [corpo] art. 4 n.º 3 (vigor 2026-03-10). First tranche: 10 % of the subscribed capital, paid within
five days after entry into force (euros). -/
def firstTrancheEur (r : Nat) : Nat := initialCapitalEur r / 10

/-- Source: DL 42/2010 [corpo] art. 4 n.º 3 (vigor 2026-03-10). The first tranche is timely iff paid within five days
after entry into force. -/
def firstTrancheTimely (entryIntoForce paid : Date) : Bool := onOrBefore paid (entryIntoForce.addDays 5)

/-- Source: DL 42/2010 [corpo] art. 4 n.º 3 (vigor 2026-03-10). The remainder is paid "até ao final do vigésimo ano de
duração do Fundo": a payment in year `k` of the Fund's life (1-based) is timely iff k ≤ 20. -/
def remainderTimely (yearOfLife : Nat) : Bool := 1 ≤ yearOfLife && yearOfLife ≤ 20

/-- Source: DL 42/2010 [corpo] art. 4 n.º 2 e 5 (vigor 2026-03-10). Subscribed wholly by the State; units may be
transferred for consideration only to a public company or a credit institution with seat in Portugal. -/
def unitTransferLawful (onerous publicCompany creditInstitutionPT : Bool) : Bool :=
  onerous && (publicCompany || creditInstitutionPT)

/-- Source: DL 42/2010 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The management regulation is approved by portaria within
60 days from entry into force. -/
def regulationTimely (entryIntoForce approval : Date) : Bool :=
  onOrBefore approval (entryIntoForce.addDays 60)

/-- Source: DL 42/2010 [corpo] art. 9 n.º 1 e 2 (vigor 2026-03-10). The Fund lasts 24 years from the start of its
activity, plus any extension decided by the participants; at the end it is wound up for the participants. -/
def fundLifeYears (extension : Nat) : Nat := 24 + extension

/-- Capital is never below the exact converted value, and exceeds it by less than 1000 €. -/
theorem capital_rounding (r : Nat) (hr : 0 < r) :
    1240000000 ≤ capitalUnits r * r ∧ capitalUnits r * r < 1240000000 + r := by
  unfold capitalUnits
  constructor
  · have := Nat.div_add_mod (1240000000 + r - 1) r
    have := Nat.mod_lt (1240000000 + r - 1) hr
    have : (1240000000 + r - 1) / r * r = r * ((1240000000 + r - 1) / r) := Nat.mul_comm _ _
    omega
  · have := Nat.div_mul_le_self (1240000000 + r - 1) r
    omega

/-- The two readings of the rounding differ exactly when the exact value is a multiple of 1000 €. -/
theorem capital_readings_differ_only_on_multiples (r : Nat) (hr : 0 < r) :
    capitalUnits r ≠ capitalUnitsStrict r ↔ 1240000000 % r = 0 := by
  unfold capitalUnits capitalUnitsStrict
  have h1 := Nat.div_add_mod 1240000000 r
  have h2 := Nat.mod_lt 1240000000 hr
  rcases Nat.eq_zero_or_pos (1240000000 % r) with hm | hm
  · have : (1240000000 + r - 1) = r * (1240000000 / r) + (r - 1) := by omega
    rw [this, Nat.mul_add_div hr, Nat.div_eq_of_lt (show r - 1 < r by omega)]
    simp [hm]
  · have : (1240000000 + r - 1) = r * (1240000000 / r + 1) + (1240000000 % r - 1) := by
      rw [Nat.mul_add]; omega
    rw [this, Nat.mul_add_div hr, Nat.div_eq_of_lt (show 1240000000 % r - 1 < r by omega)]
    simp; omega

/-- With a hypothetical rate of 1,3315 USD/EUR the 10 % first tranche (9 312 900 €) is not a whole number of units. -/
theorem first_tranche_not_whole_units : firstTrancheEur 13315 % 1000 ≠ 0 := by decide

/-- The remainder deadline (year 20) lies within the minimum 24-year life of the Fund, whatever the extension. -/
theorem remainder_deadline_within_life (k e : Nat) : remainderTimely k = true → k ≤ fundLifeYears e := by
  simp [remainderTimely, fundLifeYears]; omega

/-! ## DL 123/2011 art. 27 -/

/-- Source: DL 123/2011 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Organic diplomas of the MJ services are approved
within 60 days after entry into force. -/
def organicTimely (entryIntoForce approval : Date) : Bool := onOrBefore approval (entryIntoForce.addDays 60)

/-- Source: DL 123/2011 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Until its new organic diploma enters into force, a
service keeps its previous rules: the old regime applies on day `d` iff no new organic is in force by then. -/
def oldRulesApply (newOrganicInForce : Option Date) (d : Date) : Bool :=
  match newOrganicInForce with
  | none => true
  | some t => decide (d < t)

/-- A missed 60-day deadline does not end the old rules: they apply until the organic enters into force. -/
theorem late_organic_keeps_old (e t d : Date) (_hlate : organicTimely e t = false) (hd : d < t) :
    oldRulesApply (some t) d = true := by
  simp [oldRulesApply, hd]

/-! ## DL 266/2012 art. 3 n.º 2 b) -/

/-- Promoter of an investment project. -/
inductive Promoter
  | company (consolidatedTurnoverEur : Nat)
  | nonBusiness (annualBudgetEur : Nat)
  deriving Repr

/-- Source: DL 266/2012 [corpo] art. 3 n.º 2 b) (vigor 2023-06-01). IAPMEI handles national-origin investment projects
below 25 M €, except those of a company with consolidated annual turnover above 75 M € or a non-business entity with
annual budget above 40 M €. -/
def iapmeiCompetent (national : Bool) (investmentEur : Nat) (p : Promoter) : Bool :=
  national && investmentEur < 25000000 &&
    match p with
    | .company t => t ≤ 75000000
    | .nonBusiness b => b ≤ 40000000

/-- Boundaries: a 25 M € project is outside; a company with exactly 75 M € turnover is still inside. -/
theorem iapmei_boundaries :
    iapmeiCompetent true 25000000 (.company 0) = false ∧
    iapmeiCompetent true 24999999 (.company 75000000) = true ∧
    iapmeiCompetent true 24999999 (.company 75000001) = false := by decide

end Law.Acts.Varios.P1970
