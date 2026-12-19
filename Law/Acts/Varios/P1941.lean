import Law.Common

/-!
# Varios batch 1941 — DL 227/2005, DL 133/2006, DL 350/2007, DL 40/2007, DL 120/2009, DL 275/2009

## Articles formalized (text read from `data/dre.sqlite3`)
* DL 227/2005 (equivalence of foreign school qualifications):
  - art. 3: which unit an equivalence may cover (whole year / single subject) by level, and when a
    classification is attributed (`unitAllowed`, `grantsClassification`);
  - art. 7: 8-day window to ask for complementary documents, 10 days to deliver them after
    notification, liminar rejection on failure (`mayRequestComplementary`, `art7Outcome`);
  - art. 8: 30-day decision (school route), DGIDC route 8 + 30 + 8 days, fallback to the school for 30
    more days, conditional enrolment (`directDecisionDeadline`, `dgidc*`, `schoolTakesOver`,
    `conditionalEnrolment`);
  - art. 10: substitute honour declaration (n.os 1–2), placement tests (n.º 3), assessment exams by
    target qualification (n.os 5–6), 30-day exam deadline (n.º 7) (`substituteDeclarationOk`,
    `requiredExams`, `examDeadline`);
  - art. 12: yearly report due 30 October for requests of the previous school year (`reportDue`).
* DL 133/2006 (pewter objects): art. 3 market-placement conditions and 10-year retention of the
  declaration (`mayPlaceOnMarket`, `declarationRetained`); art. 12 entry into force 30 days after
  publication (`entryIntoForce133`).
* DL 350/2007 (food salt): art. 2 ≥ 90 % NaCl of the dry product (`isFoodSalt`); art. 9 accessory
  sanctions, 2-year cap for b)–e) (`accessoryWithinCap`); art. 13 60-day regulatory deadline
  (`regulationDeadline`, entry-into-force date as a parameter, not read).
* DL 40/2007 (special Medicine admission): art. 4 n.º 4 vacancies ≥ 5 % of the admissions cap
  (`vagasOk`, `minVagas`); art. 14 first application year (`applies40`).
* DL 120/2009 (Fundação Mata do Buçaco): art. 4.º-A n.º 2 concession ≤ 50 years save rebalancing
  extensions (`concessionTermOk`); anexo art. 6 board of 1 + 4, 5-year mandate renewable once
  (`boardSize`, `presidentTermsOk`); anexo art. 8 extraordinary meeting on request of a majority,
  no abstentions (`extraordinaryRequestOk`, `Vote`); anexo art. 11 n.º 2 two-thirds of the
  members for f) and g) (`consultivoApprovesFG`).
* DL 275/2009 anexo (ISCPSI): arts. 6, 7, 10, 11, 12 — eligible rank, grade and 3-year term of each
  post (`Post`, `eligible`, `grade`), and the renewal / automatic cessation regime of art. 6
  n.os 4–5 applied by arts. 7, 10, 11, 12 (`commissionOutcome`).

## Modelling choices and readings
* DL 227/2005 time limits are kept as day offsets (`Nat`); whether they are calendar or working days
  is left to the general procedural regime and not decided here.
* Art. 8 n.º 2: the DGIDC 30 days run from delivery of the requested documents if any were
  requested, else from receipt of the file. "Situações previstas no n.º 3 do artigo 6.º" is an
  input `dgidcCase` (art. 6 is outside the batch and not described).
* Art. 10 n.º 1: the honour declaration may be signed by the applicant, or (if a minor) by the
  encarregado de educação or substitute; n.º 2 the centro de acolhimento is admissible only where
  no diplomatic mission exists. "Motivos devidamente fundamentados" is a `Bool` input.
* Art. 10 n.º 6 names only científico-humanístico courses and courses conferring professional
  qualification; other secondary paths have no listed exams here (`requiredExams` returns `none`).
  Noted, not claimed as a finding (the DB text alone does not show such a path exists).
* DL 133/2006 art. 12: "30 dias após a sua publicação" read as publication date (2006-07-12, DB
  header) + 30 days = 2006-08-11.
* DL 40/2007 art. 4 n.º 4 "não pode ser inferior a 5 %" read exactly: `100 * vagas ≥ 5 * cap`.
* DL 275/2009 art. 6: if the 90-day information (n.º 5) fails the commission ceases (no gestão
  corrente clause in n.º 5); if only the 30-day communication (n.º 4) fails it ceases with gestão
  corrente until the new holder takes office. Art. 10 n.º 6 / 11 n.º 6 / 12 n.º 5 refer to
  "n.os 4 e 5 do artigo 7.º", where art. 7 n.º 4 itself refers back to art. 6 n.os 4–5 (and
  art. 7 n.º 5 is the dismissal power); read as applying the same regime — chained reference,
  noted only.
* DL 120/2009 art. 4.º-A n.º 2: the rebalancing extension is uncapped in this article; noted only.

## Findings
None.

## Left out
* DL 227/2005 art. 4 (equivalence criteria, judgment) and art. 14 (spent transitional rule) and
  DL 133/2006 art. 9 (competence), see triage. Composition clauses (DL 275/2009 arts. 10–12 n.º 2,
  DL 120/2009 art. 6 n.º 3) and competences are organisational and not encoded.
-/

namespace Law.Acts.Varios.P1941
open Law

/-! ## DL 227/2005 art. 3 -/

/-- School level of the equivalence. -/
inductive Level | basico1 | basico2 | basico3 | secundario
  deriving DecidableEq, Repr

inductive Unit | wholeYear | subject
  deriving DecidableEq, Repr

/-- Source: DL 227/2005 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Whole-year equivalence in básico and secundário; per-subject only in 3.º ciclo and secundário. -/
def unitAllowed : Level → Unit → Bool
  | _, .wholeYear => true
  | .basico3, .subject => true
  | .secundario, .subject => true
  | _, .subject => false

/-- Source: DL 227/2005 [decreto] art. 3 n.os 3-4 (vigor 1900-01-01). Classification: always in secundário; in básico only if requested for a concurso. -/
def grantsClassification (l : Level) (requestedForConcurso : Bool) : Bool :=
  match l with
  | .secundario => true
  | _ => requestedForConcurso

theorem cycles12_wholeYear_only (l : Level) (h : l = .basico1 ∨ l = .basico2) :
    unitAllowed l .subject = false := by
  rcases h with rfl | rfl <;> rfl

/-! ## DL 227/2005 art. 7 -/

/-- Source: DL 227/2005 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Complementary documents may be requested within 8 days of delivery (or DGIDC receipt). -/
def mayRequestComplementary (daysSinceStart : Nat) : Bool := daysSinceStart ≤ 8

inductive Art7Outcome | proceeds | rejectedLiminarly
  deriving DecidableEq, Repr

/-- Source: DL 227/2005 [decreto] art. 7 n.os 5-6 (vigor 1900-01-01). Missing documents within 10 days of notification, else liminar rejection and return of documents. -/
def art7Outcome (notifiedDay : Nat) (deliveredDay : Option Nat) : Art7Outcome :=
  match deliveredDay with
  | some d => if d ≤ notifiedDay + 10 then .proceeds else .rejectedLiminarly
  | none => .rejectedLiminarly

/-! ## DL 227/2005 art. 8 -/

/-- Source: DL 227/2005 [decreto] art. 8 n.º 1 (vigor 1900-01-01). School route: decision within 30 days of delivery of the art. 7 n.º 4 documents. -/
def directDecisionDeadline (docsDay : Nat) : Nat := docsDay + 30

/-- Source: DL 227/2005 [decreto] art. 8 n.º 2 (vigor 1900-01-01). DGIDC route: the school forwards the file within 8 days. -/
def dgidcSendDeadline (day : Nat) : Nat := day + 8

/-- Source: DL 227/2005 [decreto] art. 8 n.º 2 (vigor 1900-01-01). DGIDC decides within 30 days of receipt, or of delivery of requested documents. -/
def dgidcStart (receiptDay : Nat) (requestedDocsDay : Option Nat) : Nat :=
  match requestedDocsDay with
  | some d => d
  | none => receiptDay

def dgidcDecisionDeadline (start : Nat) : Nat := start + 30

/-- Source: DL 227/2005 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Notification within 8 days of the decision. -/
def dgidcNotifyDeadline (decisionDay : Nat) : Nat := decisionDay + 8

/-- Source: DL 227/2005 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Without notification within the n.º 2 and 3 limits the school becomes competent. -/
def schoolTakesOver (start : Nat) (notifiedDay : Option Nat) : Bool :=
  match notifiedDay with
  | none => true
  | some n => decide (dgidcNotifyDeadline (dgidcDecisionDeadline start) < n)

/-- Source: DL 227/2005 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The school then decides within the following 30 days. -/
def schoolFallbackDeadline (start : Nat) : Nat := dgidcNotifyDeadline (dgidcDecisionDeadline start) + 30

/-- Source: DL 227/2005 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Conditional enrolment while pending, for continuation of básico/secundário studies. -/
def conditionalEnrolment (pending forContinuingBasicOrSecondary : Bool) : Bool :=
  pending && forContinuingBasicOrSecondary

/-- Worst case: if the school forwards on the last day and nobody notifies, the final decision
    deadline in the DGIDC route is 76 days after the start, against 30 in the school route. -/
theorem dgidc_worst_case (s : Nat) :
    schoolFallbackDeadline (dgidcSendDeadline s) = s + 76 ∧ directDecisionDeadline s = s + 30 := by
  unfold schoolFallbackDeadline dgidcSendDeadline dgidcNotifyDeadline dgidcDecisionDeadline
    directDecisionDeadline
  omega

/-- A notification on the last permitted day keeps DGIDC competent. -/
theorem notify_on_last_day (start : Nat) :
    schoolTakesOver start (some (start + 38)) = false := by
  simp [schoolTakesOver, dgidcNotifyDeadline, dgidcDecisionDeadline]

/-! ## DL 227/2005 art. 10 -/

inductive Signer | applicant | guardian
  deriving DecidableEq, Repr

/-- Source: DL 227/2005 [decreto] art. 10 n.os 1-2 (vigor 1900-01-01). Admissibility of the honour declaration replacing missing proof of qualifications. -/
def substituteDeclarationOk (motivesFounded : Bool) (signer : Signer) (minor : Bool)
    (missionExists missionDecl centroDecl : Bool) : Bool :=
  motivesFounded
  && (match signer with | .applicant => true | .guardian => minor)
  && (if missionExists then missionDecl else centroDecl)

/-- Source: DL 227/2005 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Placement tests precede ingress into básico or secundário. -/
def placementTestsRequired (art10Case wantsBasicOrSecondaryIngress : Bool) : Bool :=
  art10Case && wantsBasicOrSecondaryIngress

/-- Target qualification of an art. 10 applicant. -/
inductive Target | basico2 | basico3 | secCientificoHumanistico | secProfissional | secOther
  deriving DecidableEq, Repr

inductive Exam | portuguesNaoMaterna | matematica | formacaoEspecifica | formacaoCientifica
  | formacaoTecnologica
  deriving DecidableEq, Repr

/-- Source: DL 227/2005 [decreto] art. 10 n.os 5-6 (vigor 1900-01-01). Exams by target; `none` where the article lists none. -/
def requiredExams : Target → Option (List Exam)
  | .basico2 | .basico3 => some [.portuguesNaoMaterna, .matematica]
  | .secCientificoHumanistico =>
      some [.portuguesNaoMaterna, .formacaoEspecifica, .formacaoEspecifica]
  | .secProfissional => some [.portuguesNaoMaterna, .formacaoCientifica, .formacaoTecnologica]
  | .secOther => none

/-- Source: DL 227/2005 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Exams held within 30 days of delivery of the request. -/
def examDeadline (deliveryDay : Nat) : Nat := deliveryDay + 30

theorem exams_include_portuguese (t : Target) (l : List Exam) (h : requiredExams t = some l) :
    Exam.portuguesNaoMaterna ∈ l := by
  cases t <;> simp [requiredExams] at h <;> subst h <;> simp

theorem secondary_three_exams (t : Target) (l : List Exam)
    (ht : t = .secCientificoHumanistico ∨ t = .secProfissional) (h : requiredExams t = some l) :
    l.length = 3 := by
  rcases ht with rfl | rfl <;> simp [requiredExams] at h <;> subst h <;> rfl

/-! ## DL 227/2005 art. 12 -/

/-- Source: DL 227/2005 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Report on school year `Y/Y+1` requests due 30 October of `Y+1`, if the school admitted any. -/
def reportDue (schoolYearStart : Nat) (admittedAny : Bool) : Option Date :=
  if admittedAny then some ⟨schoolYearStart + 1, 10, 30⟩ else none

/-! ## DL 133/2006 -/

structure PewterLot where
  meetsEN611_2_specs : Bool   -- n.os 3 e 4 da norma EN 611-2
  permanentMarking : Bool     -- n.º 6 da norma, permanente
  nameOrTradeMark : Bool
  wordEstanho : Bool
  declarationIssued : Bool
  voluntaryMarkConfusable : Bool

/-- Source: DL 133/2006 [decreto] art. 3 n.os 1-4 (vigor 1900-01-01). Release for free circulation / placing on the market of pewter objects. -/
def mayPlaceOnMarket (p : PewterLot) : Bool :=
  p.meetsEN611_2_specs && p.permanentMarking && p.nameOrTradeMark && p.wordEstanho
  && p.declarationIssued && !p.voluntaryMarkConfusable

/-- Source: DL 133/2006 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Declaration kept for 10 years. -/
def declarationRetained (issueYear currentYear : Nat) : Bool := currentYear ≤ issueYear + 10

/-- Source: DL 133/2006 [decreto] art. 12 (vigor 1900-01-01). Entry into force 30 days after publication (2006-07-12). -/
def entryIntoForce133 : Date := Date.addDays ⟨2006, 7, 12⟩ 30

theorem entryIntoForce133_value : entryIntoForce133 = ⟨2006, 8, 11⟩ := by decide +kernel

/-! ## DL 350/2007 -/

/-- Source: DL 350/2007 [corpo] art. 2 (vigor 1900-01-01). «Sal alimentar»: at least 90 % sodium chloride of the dry product (masses in any common unit). -/
def isFoodSalt (crystallineNatural : Bool) (naclMass dryMass : Nat) : Bool :=
  crystallineNatural && decide (100 * naclMass ≥ 90 * dryMass)

inductive Accessory | lossOfObjects | subsidies | fairs | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 350/2007 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Sanctions b) to e) last at most 2 years (24 months) from the final decision; a) has no duration. -/
def accessoryWithinCap : Accessory → Nat → Bool
  | .lossOfObjects, _ => true
  | _, months => months ≤ 24

/-- Source: DL 350/2007 [corpo] art. 13 (vigor 1900-01-01). The regulating portaria is due 60 days after entry into force (date a parameter). -/
def regulationDeadline (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 60

/-! ## DL 40/2007 -/

/-- Source: DL 40/2007 [corpo] art. 4 n.º 4 (vigor 2026-01-19). Special-contest vacancies not below 5 % of the A3ES admissions cap. -/
def vagasOk (vagas cap : Nat) : Bool := 5 * cap ≤ 100 * vagas

/-- Least admissible number of vacancies: ⌈5 % · cap⌉. -/
def minVagas (cap : Nat) : Nat := (5 * cap + 99) / 100

theorem minVagas_least (cap v : Nat) : vagasOk v cap = true ↔ minVagas cap ≤ v := by
  simp [vagasOk, minVagas]; omega

/-- Source: DL 40/2007 [corpo] art. 14 (vigor 1900-01-01). Applies from the 2007-2008 application (art. 13 from 2008-2009); `startYear` is the first year of the school year. -/
def applies40 (article startYear : Nat) : Bool :=
  if article = 13 then 2008 ≤ startYear else 2007 ≤ startYear

/-! ## DL 120/2009 -/

/-- Source: DL 120/2009 [decreto] art. 4-A n.º 2 (vigor 2021-06-17). Concession term ≤ 50 years, save extension imposed by economic-financial rebalancing. -/
def concessionTermOk (years : Nat) (rebalancingExtension : Bool) : Bool :=
  years ≤ 50 || rebalancingExtension

/-- Source: DL 120/2009 [anexo] art. 6 n.º 1 (vigor 2021-06-17). Board: president plus four non-executive members. -/
def boardSize : Nat := 1 + 4

/-- Source: DL 120/2009 [anexo] art. 6 n.º 4 (vigor 2021-06-17). Five-year mandate, renewable once: at most two consecutive mandates. -/
def presidentTermsOk (consecutiveMandates : Nat) : Bool := consecutiveMandates ≤ 2

def presidentMaxYears : Nat := 5 * 2

theorem president_max_ten_years (n : Nat) (h : presidentTermsOk n = true) : 5 * n ≤ presidentMaxYears := by
  simp [presidentTermsOk, presidentMaxYears] at *; omega

/-- Source: DL 120/2009 [anexo] art. 8 n.º 1 (vigor 2021-06-17). Extraordinary meeting: convened by the president on own initiative or at the request of a majority of the members. -/
def extraordinaryRequestOk (presidentInitiative : Bool) (requesters : Nat) : Bool :=
  presidentInitiative || decide (2 * requesters > boardSize)

theorem three_requesters_suffice : extraordinaryRequestOk false 3 = true ∧
    extraordinaryRequestOk false 2 = false := by decide

/-- Source: DL 120/2009 [anexo] art. 8 n.º 2 (vigor 2021-06-17). No abstentions: every vote is for or against. -/
inductive Vote | favor | against
  deriving DecidableEq, Repr

/-- Source: DL 120/2009 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Opinions under n.º 1 f) and g): two thirds of the members of the conselho consultivo (membership a parameter). -/
def consultivoApprovesFG (votesFor members : Nat) : Bool := 2 * members ≤ 3 * votesFor

/-- The quorum is of members, not of those present: with 9 members, 5 votes in favour fail
    even if the 4 others are absent. -/
theorem absentees_count_against : consultivoApprovesFG 5 9 = false ∧ consultivoApprovesFG 6 9 = true := by
  decide

/-! ## DL 275/2009 anexo (ISCPSI) -/

inductive Rank | subcomissario | comissario | subintendente | intendente | superintendente
  | superintendenteChefe
  deriving DecidableEq, Repr

inductive Grade | superior2 | intermedia1 | intermedia2 | none
  deriving DecidableEq, Repr

inductive Post | director | directorAdjunto | directorEnsino | directorEstagio
  | directorInvestigacao | comandanteAlunos | adjuntoComandante | comandanteCurso
  deriving DecidableEq, Repr

/-- Source: DL 275/2009 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Director chosen among superintendentes-chefes.
    Source: DL 275/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Director-adjunto among superintendentes.
    Source: DL 275/2009 [anexo] art. 10 n.os 5 e 7 (vigor 1900-01-01). Director de ensino superintendente; director de estágio subintendente.
    Source: DL 275/2009 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Director of the research centre among intendentes.
    Source: DL 275/2009 [anexo] art. 12 n.os 4, 6 e 7 (vigor 1900-01-01). Comandante intendente; adjunto subintendente; course commanders comissário or subcomissário. -/
def eligible : Post → Rank → Bool
  | .director, r => r == .superintendenteChefe
  | .directorAdjunto, r => r == .superintendente
  | .directorEnsino, r => r == .superintendente
  | .directorEstagio, r => r == .subintendente
  | .directorInvestigacao, r => r == .intendente
  | .comandanteAlunos, r => r == .intendente
  | .adjuntoComandante, r => r == .subintendente
  | .comandanteCurso, r => r == .comissario || r == .subcomissario

/-- Source: DL 275/2009 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Director: direcção superior de 2.º grau; arts. 7 n.º 2, 10 n.º 4: intermédia 1.º grau; arts. 11 n.º 4, 12 n.º 3: intermédia 2.º grau. -/
def grade : Post → Grade
  | .director => .superior2
  | .directorAdjunto | .directorEnsino => .intermedia1
  | .directorInvestigacao | .comandanteAlunos => .intermedia2
  | _ => .none

/-- Source: DL 275/2009 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Commission of service of three years, renewable (same in arts. 7 n.º 3, 10 n.º 5, 11 n.º 5, 12 n.º 4). -/
def commissionYears (p : Post) : Option Nat :=
  if grade p = .none then none else some 3

inductive CommissionOutcome | renewed | ceasedGestaoCorrente | ceased
  deriving DecidableEq, Repr

/-- Source: DL 275/2009 [anexo] art. 6 n.os 4-5 (vigor 1900-01-01). Renewal needs the competent entity informed ≥ 90 days and the holder told ≥ 30 days before the term; otherwise automatic cessation.
    Source: DL 275/2009 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Same regime for the director-adjunto (and, via art. 7, for arts. 10 n.º 6, 11 n.º 6, 12 n.º 5). -/
def commissionOutcome (renewalDecided : Bool) (informedDaysBefore communicatedDaysBefore : Option Nat) :
    CommissionOutcome :=
  match informedDaysBefore with
  | none => .ceased
  | some i =>
    if i < 90 then .ceased
    else match communicatedDaysBefore with
      | none => .ceasedGestaoCorrente
      | some c => if 30 ≤ c && renewalDecided then .renewed else .ceasedGestaoCorrente

theorem renewed_iff (b : Bool) (i c : Option Nat) :
    commissionOutcome b i c = .renewed ↔
      b = true ∧ (∃ x, i = some x ∧ 90 ≤ x) ∧ (∃ y, c = some y ∧ 30 ≤ y) := by
  unfold commissionOutcome
  cases i with
  | none => simp
  | some x =>
    cases c with
    | none => by_cases hx : x < 90 <;> simp [hx]
    | some y =>
      by_cases hx : x < 90 <;> by_cases hy : 30 ≤ y <;> cases b <;> simp [hx, hy] <;> omega

/-- The two senior posts draw from different ranks, so no officer is eligible for both. -/
theorem director_adjunto_disjoint (r : Rank) :
    ¬ (eligible .director r = true ∧ eligible .directorAdjunto r = true) := by
  cases r <;> decide

end Law.Acts.Varios.P1941
