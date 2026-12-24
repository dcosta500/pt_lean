import Law.Common
import Law.CRP.Maiorias
import Law.CRP.Presidente
import Law.CRP.Governo

/-!
# Constituição (act `Decreto de aprovação da Constituição - Diário da República 86/1976`), batch 013

Text read from `data/dre.sqlite3`, ctx `corpo`. The modules `Law/CRP/*` already model several of these
articles (majorities, presidential election windows, censure); they are imported and reused here, and the
citations below tie each rule to the DB row of this batch.

## Articles formalized
* art. 19 (state of siege / emergency: grounds, emergency = partial suspension, 15-day cap, rights never affected).
* art. 27 (lawful deprivation of liberty: conviction, security measure, the eight exceptions; the 3-year threshold;
  duty to indemnify).
* art. 28 (48-hour judicial review of detention; subsidiarity of preventive detention).
* art. 31 (habeas corpus: standing, 8-day decision).
* art. 112 n.ºs 1, 2, 6, 8 (kinds of legislative act, subordination of authorised / developing decrees-laws,
  form of Government regulations, form of transposition of EU acts).
* art. 113 n.º 6 (new elections within 60 days of a dissolution, under the electoral law in force at dissolution).
* art. 124 n.ºs 1-2, art. 125, art. 128 (presidential candidacies, election date, mandate).
* art. 129 (absence of the President from the national territory; loss of office).
* art. 157 and art. 196 (immunities of Deputados and of members of the Government).
* art. 162 d) (deadline for presenting the State accounts).
* art. 168 n.ºs 3-6 (committee / plenary vote in the specialty; organic-law and two-thirds majorities).
* art. 169 (parliamentary review of decrees-laws: 10 Deputados, 30 days, 10 and 15 plenary meetings).
* art. 172 n.ºs 1-2 (periods in which the Assembleia cannot be dissolved; legal non-existence).
* art. 175 b) (election of the President and Mesa; vice-presidents proposed by the four largest groups).
* art. 178 n.º 4 (mandatory inquiry committees on request of one fifth; one per Deputado and session).
* art. 192, art. 194 (programme of the Government; censure motions).
* art. 214 n.º 2, art. 220 n.º 3, art. 222 n.ºs 1-3 (mandates of the TdC President, the PGR and TC judges;
  composition of the TC).
* art. 233 n.ºs 2-4 (Representante da República: 15 / 8 / 20-day periods).

## Modelling choices and readings
* Instants are natural numbers (days, or hours for art. 28 n.º 1 and art. 194 n.º 2) counted by the caller from the
  triggering event. "No prazo de N dias" / "nos N dias seguintes" means the act happens at `t` with
  `start < t ≤ start + N` (or `t ≤ start + N` where the act may happen on the trigger day).
* Facts left to judgment ("fortes indícios", "adequadamente fundamentada", proportionality, "menor gravidade") are
  `Bool` inputs. The legal framework in art. 27 n.º 3 ("pelo tempo e nas condições que a lei determinar") is a Bool.
* "Superior a três anos" (art. 27 n.º 3 b), 157, 196) is a strict comparison on the maximum penalty in months
  (`> 36`).
* Art. 196 n.º 2 and art. 157 n.º 4 "crime do tipo referido": read as the type of crime (doloso, maximum above three
  years), not the flagrante delito circumstance.
* Majorities reuse `Law.CRP.Maiorias.Vote` (`n` in office, `p` present, `yes`, `no`).
* Art. 172 n.º 1 "seis meses" and "último semestre" are given by the caller as day counts `H` and `S`.
* Art. 162 d) "até 31 de Dezembro do ano subsequente" is read on `Law.Date`: the accounts of year `y` are on time iff
  presented on or before 31 December of `y + 1`.
* Art. 178 n.º 4: "até ao limite de uma por Deputado e por sessão legislativa" read as: each Deputado may sign at most
  one mandatory request per session (so mandatory requests in one session have disjoint signatories).

## Findings
None. Consequences worth knowing (not defects):
* `deputy_preventive_detention_needs_authorisation`: outside flagrante delito no Deputado can be held under
  art. 27 n.º 3 b) without the Assembleia's authorisation, even when the crime qualifies.
* `mandatory_inquiries_le_five`: one fifth per request and one request per Deputado per session cap the mandatory
  inquiry committees at five per session.
* `emergency_never_suspends_all`, `nonDerogable_never_suspended`.
* `prolonged_review_needs_both`: art. 169 n.º 5 lapses only when the session has ended *and* 15 plenary meetings have
  passed; the 10-meeting lapse of the suspension (n.º 3) always comes first.

## Notes
* Art. 112 n.º 7 ends with ";" in the DB text (no further words): a DB/drafting artefact, harmless.
* Art. 168 n.º 6 b)-f) and n.º 4 refer to matters of other articles (118, 121, 148, 149, 164, 165, 239, 255); they are
  modelled as an enumeration of labels only, the matters themselves were not read.

## Left out
Art. 19 n.ºs 4, 7, 8 (proportionality, competence: judgment); art. 27 n.ºs 1, 4 (information duty), art. 28 n.º 3;
art. 31 n.º 1 (competent court); art. 112 n.ºs 3-5, 7 (value of laws, regional scope, regulations' citation duty);
art. 113 n.ºs 1-5, 7 (principles); art. 124 n.º 3, art. 162 a)-c), e), art. 168 n.ºs 1-2; art. 175 a), c);
art. 178 n.ºs 1-3, 5-7; art. 214 n.ºs 1, 3-4; art. 220 n.ºs 1-2; art. 222 n.ºs 4-6; art. 233 n.ºs 1, 5:
competences, composition or references with nothing to compute.
-/

namespace Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P013

open Law
open Law.CRP.Maiorias (Vote absInOffice qualPresent)

/-! ## Art. 19 — Suspension of rights -/

/-- Grounds for a state of siege or of emergency. -/
inductive ExceptionGround
  | foreignAggression     -- agressão efectiva ou iminente por forças estrangeiras
  | constitutionalThreat  -- grave ameaça ou perturbação da ordem constitucional democrática
  | publicCalamity        -- calamidade pública
  deriving DecidableEq, Repr

inductive ExceptionKind | siege | emergency
  deriving DecidableEq, Repr

/-- Rights, freedoms and guarantees. The first eight are those of art. 19 n.º 6. -/
inductive Right
  | life | personalIntegrity | personalIdentity | civilCapacity | citizenship
  | nonRetroactivityCriminalLaw | defenceOfAccused | conscienceReligion
  | movement | assembly | expression | domicile
  deriving DecidableEq, Repr

def allRights : List Right :=
  [.life, .personalIntegrity, .personalIdentity, .civilCapacity, .citizenship,
   .nonRetroactivityCriminalLaw, .defenceOfAccused, .conscienceReligion,
   .movement, .assembly, .expression, .domicile]

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 19 n.º 6 (vigor 1989-08-07).
The declaration may in no case affect life, personal integrity, personal identity, civil capacity, citizenship,
non-retroactivity of criminal law, the defence of the accused, freedom of conscience and religion. -/
def nonDerogable : Right → Bool
  | .life | .personalIntegrity | .personalIdentity | .civilCapacity | .citizenship
  | .nonRetroactivityCriminalLaw | .defenceOfAccused | .conscienceReligion => true
  | _ => false

/-- A declaration of a state of exception. -/
structure Declaration where
  kind : ExceptionKind
  ground : Option ExceptionGround       -- `none`: none of the n.º 2 grounds
  lesserGravity : Bool                  -- n.º 3: grounds "de menor gravidade"
  dueToWar : Bool                       -- n.º 5: in consequence of a declaration of war
  warLimitDays : Nat                    -- n.º 5: the duration fixed by law in that case
  durationDays : Nat
  wellFounded : Bool                    -- n.º 5: "adequadamente fundamentada"
  suspended : Right → Bool              -- n.º 5: specification of the suspended rights

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 19 n.º 5 (vigor 1989-08-07).
A declared state lasts at most fifteen days, or the duration fixed by law when declared in consequence of a
declaration of war; renewals are separate declarations under the same limits. -/
def durationCap (d : Declaration) : Nat := if d.dueToWar then d.warLimitDays else 15

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 19 n.ºs 1-3, 5-6 (vigor 1989-08-07).
Validity of a declaration: one of the n.º 2 grounds; emergency only for grounds of lesser gravity and suspending only
some ("alguns") of the suspendable rights; reasoned, within the duration cap, and never touching the n.º 6 rights.
Siege is the declaration for grounds that are not of lesser gravity (n.º 3 read a contrario). -/
def validDeclaration (d : Declaration) : Prop :=
  d.ground.isSome ∧ d.wellFounded = true ∧ d.durationDays ≤ durationCap d ∧
  (∀ r, nonDerogable r = true → d.suspended r = false) ∧
  (d.kind = .emergency →
     d.lesserGravity = true ∧ ∃ r, nonDerogable r = false ∧ d.suspended r = false)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 19 n.º 1 (vigor 1989-08-07).
Organs of sovereignty may suspend the exercise of a right only under a validly declared state of siege or emergency. -/
def suspensionLawful (declared : Option Declaration) (r : Right) : Prop :=
  match declared with
  | none => False
  | some d => validDeclaration d ∧ d.suspended r = true

theorem nonDerogable_never_suspended (dd : Option Declaration) (r : Right) (h : nonDerogable r = true) :
    ¬ suspensionLawful dd r := by
  cases dd with
  | none => simp [suspensionLawful]
  | some d => intro ⟨hv, hs⟩; have := hv.2.2.2.1 r h; simp_all

/-- An emergency never suspends every suspendable right. -/
theorem emergency_never_suspends_all (d : Declaration) (hv : validDeclaration d) (hk : d.kind = .emergency) :
    ¬ ∀ r, nonDerogable r = false → d.suspended r = true := by
  intro hall
  obtain ⟨_, r, hr, hs⟩ := hv.2.2.2.2 hk
  have := hall r hr; simp_all

theorem nonDerogable_count : (allRights.filter nonDerogable).length = 8 := by decide

/-- Outside war, a period of `N` days under exception needs at least `⌈N/15⌉` declarations. -/
theorem renewals_needed (l : List Nat) (N : Nat) (h : ∀ x ∈ l, x ≤ 15) (hN : N ≤ l.sum) :
    N ≤ 15 * l.length := by
  induction l generalizing N with
  | nil => simp at hN; simp; omega
  | cons a t ih =>
    have ha := h a (by simp)
    have iht := ih t.sum (fun x hx => h x (by simp [hx])) (Nat.le_refl _)
    simp at hN ⊢; omega

/-! ## Art. 27 — Liberty and security -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 27 n.º 3 b) (vigor 1997-10-05).
A crime qualifies when it is doloso and its maximum prison penalty is above three years (`maxMonths > 36`). -/
def qualifyingCrime (doloso : Bool) (maxMonths : Nat) : Prop := doloso = true ∧ maxMonths > 36

/-- The exceptions of art. 27 n.º 3 a)-h). -/
inductive LibertyException
  | flagrante                              -- a)
  | preventive (doloso : Bool) (maxMonths : Nat) (strongEvidence : Bool)  -- b)
  | irregularEntryOrExtradition (judicialControl : Bool)                   -- c)
  | militaryDiscipline (appealToCourt : Bool)                              -- d)
  | minorProtection (orderedByCourt : Bool)                                -- e)
  | courtDisobedienceOrAppearance (judicialDecision : Bool)                -- f)
  | identification (strictlyNecessary : Bool)                              -- g)
  | psychiatricInternment (judicialAuthority : Bool)                       -- h)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 27 n.º 3 (vigor 1997-10-05).
Conditions of each exception (the time and conditions are left to the law: `withinLaw`). -/
def exceptionApplies : LibertyException → Prop
  | .flagrante => True
  | .preventive d m e => e = true ∧ qualifyingCrime d m
  | .irregularEntryOrExtradition j => j = true
  | .militaryDiscipline a => a = true
  | .minorProtection c => c = true
  | .courtDisobedienceOrAppearance j => j = true
  | .identification s => s = true
  | .psychiatricInternment j => j = true

/-- Grounds for depriving a person of liberty. -/
inductive DeprivationGround
  | conviction (prisonPunishable : Bool)   -- n.º 2: judicial conviction for an act punished with prison
  | securityMeasure                        -- n.º 2: judicial application of a medida de segurança
  | exception (e : LibertyException)       -- n.º 3
  | other

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 27 n.ºs 2-3 (vigor 1997-10-05).
Deprivation of liberty is lawful only on a conviction for an act punishable with prison, a judicial security measure,
or one of the exceptions of n.º 3 within the time and conditions set by law. -/
def deprivationLawful (g : DeprivationGround) (withinLaw : Bool) : Prop :=
  match g with
  | .conviction p => p = true
  | .securityMeasure => True
  | .exception e => exceptionApplies e ∧ withinLaw = true
  | .other => False

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 27 n.º 5 (vigor 1997-10-05).
Unlawful deprivation of liberty makes the State liable to indemnify the person. -/
def stateMustIndemnify (g : DeprivationGround) (withinLaw : Bool) : Prop := ¬ deprivationLawful g withinLaw

/-! ## Art. 28 — Preventive detention -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 28 n.º 1 (vigor 1997-10-05).
A detention must be brought before a judge within at most forty-eight hours (`hours` since the detention). -/
def detentionReviewedInTime (hours : Nat) : Prop := hours ≤ 48

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 28 n.ºs 2, 4 (vigor 1997-10-05).
Preventive detention is exceptional: never ordered or kept when bail or another more favourable legal measure can be
applied, and within the legal time limits (`withinLegalLimit`). -/
def preventiveDetentionAllowed (lesserMeasureSuffices withinLegalLimit : Bool) : Prop :=
  lesserMeasureSuffices = false ∧ withinLegalLimit = true

/-! ## Art. 31 — Habeas corpus -/

inductive Petitioner
  | detainee
  | citizen (politicalRights : Bool)
  | other

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 31 n.º 2 (vigor 1997-10-05).
Habeas corpus may be requested by the detainee himself or by any citizen enjoying his political rights. -/
def habeasStanding : Petitioner → Prop
  | .detainee => True
  | .citizen p => p = true
  | .other => False

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 31 n.º 3 (vigor 1997-10-05).
The judge decides the request within eight days (`days` since the request), in an adversarial hearing. -/
def habeasDecidedInTime (days : Nat) (adversarialHearing : Bool) : Prop := days ≤ 8 ∧ adversarialHearing = true

/-! ## Art. 112 — Normative acts -/

inductive ActKind
  | lei | decretoLei | decretoLegislativoRegional
  | decretoRegulamentar | otherRegulation | other
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 112 n.ºs 1, 5 (vigor 2004-07-29).
The legislative acts are exactly laws, decrees-laws and regional legislative decrees; no law may create others. -/
def isLegislativeAct : ActKind → Bool
  | .lei | .decretoLei | .decretoLegislativoRegional => true
  | _ => false

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 112 n.º 2 (vigor 2004-07-29).
Laws and decrees-laws have equal value, except that a decree-law issued under a legislative authorisation, or
developing the general bases of a legal regime, is subordinate to the corresponding law. -/
def decreeLawSubordinate (underAuthorisation developsBases : Bool) : Bool := underAuthorisation || developsBases

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 112 n.º 6 (vigor 2004-07-29).
Government regulations take the form of decreto regulamentar when the law they regulate so requires, and for
independent regulations. -/
def regulationForm (lawRequiresDR independent : Bool) : ActKind :=
  if lawRequiresDR || independent then .decretoRegulamentar else .otherRegulation

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 112 n.º 8 (vigor 2004-07-29).
EU acts are transposed by law, decree-law or (within the n.º 4 regional scope) regional legislative decree. -/
def validTransposition (k : ActKind) (withinRegionalScope : Bool) : Bool :=
  match k with
  | .lei | .decretoLei => true
  | .decretoLegislativoRegional => withinRegionalScope
  | _ => false

theorem transposition_is_legislative (k : ActKind) (b : Bool) (h : validTransposition k b = true) :
    isLegislativeAct k = true := by
  cases k <;> simp_all [validTransposition, isLegislativeAct]

/-! ## Art. 113 n.º 6 — Elections after a dissolution -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 113 n.º 6 (vigor 1997-10-05).
The act dissolving a collegial organ elected by direct suffrage must fix the date of new elections, held within the
following sixty days under the electoral law in force at the dissolution; otherwise the act is legally non-existent. -/
def dissolutionActExists (D : Nat) (electionDay : Option Nat) (lawOfDissolutionTime : Bool) : Prop :=
  match electionDay with
  | none => False
  | some E => D < E ∧ E ≤ D + 60 ∧ lawOfDissolutionTime = true

/-! ## Arts. 124, 125, 128 — Presidential election and mandate -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 124 n.ºs 1-2 (vigor 1997-10-05).
A candidacy is proposed by 7 500 to 15 000 voters and filed with the Tribunal Constitucional at least thirty days before
the election day (`filed`, `election` in days). -/
def candidacyValid (proposers filed election : Nat) : Prop :=
  7500 ≤ proposers ∧ proposers ≤ 15000 ∧ filed + 30 ≤ election

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 125 n.ºs 1-3 (vigor 1997-10-05).
Election day `x`: in the sixty days before the end `T` of the predecessor's mandate (or after the vacancy), not within
ninety days of an Assembleia election `A`; if that window is wholly excluded, within the ten days after the excluded
period (the outgoing mandate being prolonged). Uses `Law.CRP.Presidente`. -/
def electionDayOk (T A x : Nat) : Prop :=
  (Law.CRP.Presidente.regularWindow T x ∧ ¬ Law.CRP.Presidente.forbidden A x) ∨
  ((∀ y, Law.CRP.Presidente.regularWindow T y → Law.CRP.Presidente.forbidden A y) ∧
    Law.CRP.Presidente.shiftedWindow A x)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 128 n.ºs 1-2 (vigor 1997-10-05).
Nominal mandate of five years; it ends only with the inauguration of the successor, so the effective mandate runs from
the inauguration to the successor's inauguration `max(nominalEnd, successorPosse)`; after a vacancy a new full
mandate starts. `Y` is five years in days. -/
def mandateEnd (posse Y successorPosse : Nat) : Nat := max (posse + Y) successorPosse

/-- A shifted election (125 n.º 3) never shortens the mandate: it ends at or after the nominal end. -/
theorem mandate_never_shortened (posse Y s : Nat) : posse + Y ≤ mandateEnd posse Y s := by
  unfold mandateEnd; omega

/-! ## Art. 129 — Absence from the national territory -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 129 n.ºs 1-2 (vigor 1997-10-05).
Assent of the Assembleia (or its Comissão Permanente) is needed except for transit or a non-official trip of at most
five days (of which the Assembleia must be told beforehand). -/
def assentRequired (transit official : Bool) (days : Nat) : Bool :=
  !(transit || (!official && decide (days ≤ 5)))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 129 n.º 3 (vigor 1997-10-05).
Leaving without the required assent entails, by operation of law, the loss of office. -/
def lossOfOffice (transit official : Bool) (days : Nat) (assentGiven : Bool) : Bool :=
  assentRequired transit official days && !assentGiven

theorem official_trip_always_needs_assent (days : Nat) : assentRequired false true days = true := by
  simp [assentRequired]

theorem private_trip_cliff : assentRequired false false 5 = false ∧ assentRequired false false 6 = true := by decide

/-! ## Arts. 157 and 196 — Immunities -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 157 n.º 2 (vigor 1997-10-05).
A Deputado is heard as declarant or arguido only with authorisation of the Assembleia; for an arguido the authorisation
is mandatory when there are strong indications of a qualifying crime (doloso, maximum above three years). -/
def hearingAuthorisationMandatory (asArguido strongEvidence doloso : Bool) (maxMonths : Nat) : Prop :=
  asArguido = true ∧ strongEvidence = true ∧ qualifyingCrime doloso maxMonths

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 157 n.º 3 (vigor 1997-10-05).
A Deputado may be detained without authorisation only in flagrante delito for a qualifying crime. Also art. 196 n.º 1
(Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 196 n.º 1 (vigor 1997-10-05)):
the same rule for members of the Government. -/
def detentionWithoutAuthorisation (flagrante doloso : Bool) (maxMonths : Nat) : Prop :=
  flagrante = true ∧ qualifyingCrime doloso maxMonths

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 157 n.º 4 (vigor 1997-10-05).
After a final accusation the Assembleia decides on suspension; it must suspend when the crime is of the qualifying type.
Also art. 196 n.º 2 (Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 196 n.º 2
(vigor 1997-10-05)) for members of the Government. -/
def suspensionMandatory (finalAccusation doloso : Bool) (maxMonths : Nat) : Prop :=
  finalAccusation = true ∧ qualifyingCrime doloso maxMonths

/-- Art. 27 n.º 3 b) vs art. 157 n.º 3: the preventive-detention ground does not reach a Deputado outside
flagrante delito without authorisation, even when the crime qualifies. -/
theorem deputy_preventive_detention_needs_authorisation (d : Bool) (m : Nat) :
    exceptionApplies (.preventive d m true) ∧ qualifyingCrime d m → ¬ detentionWithoutAuthorisation false d m := by
  intro _ h; simp [detentionWithoutAuthorisation] at h ⊢

/-- Mandatory authorisation (n.º 2) implies the art. 27 n.º 3 b) ground would apply: same threshold. -/
theorem mandatory_hearing_matches_preventive (a e d : Bool) (m : Nat)
    (h : hearingAuthorisationMandatory a e d m) : exceptionApplies (.preventive d m e) := by
  obtain ⟨_, he, hq⟩ := h; exact ⟨he, hq⟩

/-! ## Art. 162 d) — State accounts -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 162 d) (vigor 1997-10-05).
The accounts of year `y` are presented, with the opinion of the Tribunal de Contas, by 31 December of the following
year. -/
def accountsOnTime (y : Nat) (presented : Date) : Prop := presented ≤ ⟨y + 1, 12, 31⟩

theorem accounts_next_year_ok (y : Nat) : accountsOnTime y ⟨y + 1, 12, 31⟩ ∧ ¬ accountsOnTime y ⟨y + 2, 1, 1⟩ := by
  unfold accountsOnTime
  refine ⟨Nat.le_refl _, ?_⟩
  show ¬ ((y + 2) * 10000 + 1 * 100 + 1 ≤ (y + 1) * 10000 + 12 * 100 + 31)
  omega

/-! ## Art. 168 — Discussion and voting -/

/-- Matters listed in art. 168 n.º 4 (plenary vote in the specialty) and n.º 6 (two-thirds). Labels only. -/
inductive LawMatter
  | art164 (letter : Char)   -- a matter of art. 164 by letter
  | art165q                  -- art. 165 n.º 1 q)
  | mediaRegulator           -- 168 n.º 6 a)
  | art118n2                 -- n.º 6 b)
  | art121n2                 -- n.º 6 c)
  | electoralSystem          -- n.º 6 d): arts. 148, 149 and 239 n.º 3 electoral rules
  | regionalStatutePowers    -- n.º 6 f)
  | other
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 168 n.º 4 (vigor 2004-07-29).
Laws on art. 164 a)-f), h), n), o) and art. 165 n.º 1 q) are voted in the specialty by the Plenary. -/
def plenarySpecialtyMandatory : LawMatter → Bool
  | .art164 c => c ∈ ['a', 'b', 'c', 'd', 'e', 'f', 'h', 'n', 'o']
  | .art165q => true
  | _ => false

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 168 n.º 3 (vigor 2004-07-29).
The specialty vote may be delegated to committees when the Assembleia so decides, except for the n.º 4 matters. -/
def committeeSpecialtyVote (m : LawMatter) (assemblyDecides : Bool) : Bool :=
  assemblyDecides && !plenarySpecialtyMandatory m

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 168 n.º 6 (vigor 2004-07-29).
Matters needing two thirds of those present, provided more than an absolute majority of Deputados in office. -/
def needsTwoThirds : LawMatter → Bool
  | .mediaRegulator | .art118n2 | .art121n2 | .electoralSystem | .regionalStatutePowers => true
  | .art164 c => c = 'o'
  | _ => false

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 168 n.ºs 5-6 (vigor 2004-07-29).
Final global vote: organic laws need an absolute majority of the Deputados in office; n.º 6 matters need the qualified
majority; otherwise plurality (art. 116, reused from `Law.CRP.Maiorias`). -/
def finalVotePasses (m : LawMatter) (organic : Bool) (v : Vote) : Prop :=
  (needsTwoThirds m = true → qualPresent v) ∧ (organic = true → absInOffice v) ∧ Law.CRP.Maiorias.plurality v

/-- The two-thirds route always implies the organic-law majority. -/
theorem twoThirds_implies_organic (v : Vote) (h : qualPresent v) : absInOffice v := h.2

theorem o_both_plenary_and_twoThirds :
    plenarySpecialtyMandatory (.art164 'o') = true ∧ needsTwoThirds (.art164 'o') = true := by decide

/-! ## Art. 169 — Parliamentary review of decrees-laws -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 169 n.º 1 (vigor 1997-10-05).
A decree-law (not of exclusive Government competence) may be called for review on request of ten Deputados within thirty
days of publication, not counting days in which the Assembleia's functioning is suspended (`countedDays`). -/
def reviewRequestAdmissible (exclusiveGovt : Bool) (signatories countedDays : Nat) : Prop :=
  exclusiveGovt = false ∧ signatories ≥ 10 ∧ countedDays ≤ 30

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 169 n.ºs 2-3 (vigor 1997-10-05).
Suspension of an authorised decree-law (only when amendments are proposed) lapses after ten plenary meetings without a
final decision. -/
def suspensionInForce (authorised amendmentsProposed finalDecision : Bool) (plenaryMeetings : Nat) : Prop :=
  authorised = true ∧ amendmentsProposed = true ∧ finalDecision = false ∧ plenaryMeetings < 10

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 169 n.º 5 (vigor 1997-10-05).
The review lapses if, at the end of the legislative session in course, the Assembleia has not decided (or not voted the
amending law), provided fifteen plenary meetings have passed. -/
def reviewLapsed (sessionEnded decided : Bool) (plenaryMeetings : Nat) : Prop :=
  sessionEnded = true ∧ decided = false ∧ plenaryMeetings ≥ 15

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 169 n.º 4 (vigor 1997-10-05).
After a cessation of vigência the diploma stops applying from publication of the resolution and cannot be republished in
the same legislative session. -/
def republicationAllowed (ceased sameSession : Bool) : Bool := !(ceased && sameSession)

/-- The suspension lapses (n.º 3) strictly before the process can lapse (n.º 5). -/
theorem prolonged_review_needs_both (s d : Bool) (k : Nat) (h : reviewLapsed s d k) :
    ¬ suspensionInForce true true d k := by
  unfold reviewLapsed suspensionInForce at *; omega

/-! ## Art. 172 — Dissolution -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 172 n.ºs 1-2 (vigor 1997-10-05).
The dissolution decree (day `D`) exists only if issued after the first six months (`H` days) from the election `A`,
outside the last semester (`S` days) of the President's mandate ending `T`, and not during a state of exception. -/
def dissolutionDecreeExists (A H T S D : Nat) (stateOfException : Bool) : Prop :=
  A + H < D ∧ D + S < T ∧ stateOfException = false

theorem dissolution_possible_iff (A H T S : Nat) :
    (∃ D, dissolutionDecreeExists A H T S D false) ↔ A + H + S + 1 < T := by
  unfold dissolutionDecreeExists
  constructor
  · rintro ⟨D, h1, h2, _⟩; omega
  · intro h; exact ⟨A + H + 1, by omega, by omega, rfl⟩

/-! ## Art. 175 b) — Mesa -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 175 b) (vigor 1997-10-05).
The President and the members of the Mesa are elected by absolute majority of the Deputados in office; the four
vice-presidents on proposal of the four largest groups (`rank` of the proposing group, 0 = largest). -/
def mesaElection (v : Vote) (isVicePresident : Bool) (proposerRank : Nat) : Prop :=
  absInOffice v ∧ (isVicePresident = true → proposerRank < 4)

/-! ## Art. 178 — Committees -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 178 n.º 4 (vigor 2004-07-29).
An inquiry committee must be set up when requested by one fifth of the Deputados in office (`5·k ≥ n`), within the
limit of one per Deputado per legislative session (`alreadyUsed`: some signatory already used his request). -/
def inquiryMandatory (n signatories : Nat) (alreadyUsed : Bool) : Prop :=
  5 * signatories ≥ n ∧ alreadyUsed = false

/-- In one session the mandatory requests have disjoint signatory groups, each at least one fifth: at most five. -/
theorem mandatory_inquiries_le_five (n : Nat) (hn : 0 < n) (sizes : List Nat)
    (h : ∀ s ∈ sizes, 5 * s ≥ n) (hsum : sizes.sum ≤ n) : sizes.length ≤ 5 := by
  have q := Law.CRP.Governo.len_mul_le_sum ((n + 4) / 5) sizes (fun s hs => by have := h s hs; omega)
  have h5 : n ≤ 5 * ((n + 4) / 5) := by omega
  have hq : 0 < (n + 4) / 5 := by omega
  apply Nat.le_of_not_lt
  intro hc
  have : 6 * ((n + 4) / 5) ≤ sizes.length * ((n + 4) / 5) := Nat.mul_le_mul_right _ hc
  omega

/-! ## Arts. 192 and 194 — Programme and censure -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo]
art. 192 n.ºs 1 e 3 (vigor 1997-10-05). Declaration of the Prime Minister within ten days of the
appointment; debate of at most three days. The convening of n.º 2 is a duty, not a condition. -/
def programmeOnTime (declDays debateDays : Nat) : Prop := declDays ≤ 10 ∧ debateDays ≤ 3

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo]
art. 192 n.º 4 (vigor 1997-10-05). "A rejeição do programa do Governo exige maioria absoluta dos
Deputados em efectividade de funções": nothing else, so the periods of `programmeOnTime` do not
count. `v.yes` are the votes for the rejection. -/
def programmeRejected (v : Vote) : Prop := absInOffice v

/-- A debate of four days is late; 116 votes out of 230 still reject the programme, and 115
do not. -/
example : ¬ programmeOnTime 10 4 ∧ programmeRejected ⟨230, 230, 116, 114⟩ ∧
    ¬ programmeRejected ⟨230, 230, 115, 115⟩ := by
  unfold programmeOnTime programmeRejected absInOffice
  decide

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 194 n.ºs 1-2 (vigor 1997-10-05).
A censure motion may be moved by one quarter of the Deputados in office or by any parliamentary group; it is debated
only 48 hours after presentation, for at most three days (hours). -/
def censureAdmissible (n signatories : Nat) (byGroup : Bool) (hoursSincePresented debateHours : Nat) : Prop :=
  (4 * signatories ≥ n ∨ byGroup = true) ∧ hoursSincePresented ≥ 48 ∧ debateHours ≤ 72

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 194 n.º 3 (vigor 1997-10-05).
Signatories of a censure motion that was not approved cannot present another in the same legislative session. -/
def mayPresentCensure (signedFailedThisSession : Bool) : Bool := !signedFailedThisSession

/-! ## Arts. 214, 220, 222 — Mandates and composition -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 214 n.º 2 (vigor 1997-10-05).
The President of the Tribunal de Contas has a four-year mandate (subject to dismissal by the President of the Republic). -/
def tdcPresidentTermYears : Nat := 4

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 220 n.º 3 (vigor 1997-10-05).
The Procurador-Geral da República has a six-year mandate (same proviso). -/
def pgrTermYears : Nat := 6

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 222 n.ºs 1-3 (vigor 1997-10-05).
13 judges: 10 designated by the Assembleia, 3 co-opted; 6 from among judges of the other courts, the rest jurists;
nine-year non-renewable mandate. `kd`/`kc` career judges among designated/co-opted; `served` previous mandates. -/
def tcCompositionOk (designated coopted kd kc : Nat) : Prop :=
  designated = 10 ∧ coopted = 3 ∧ kd ≤ designated ∧ kc ≤ coopted ∧ kd + kc = 6

def tcJudgeTermYears : Nat := 9

def tcMayBeAppointed (previousMandates : Nat) : Bool := previousMandates == 0

theorem tc_designated_career_range (d c kd kc : Nat) (h : tcCompositionOk d c kd kc) : 3 ≤ kd ∧ kd ≤ 6 := by
  unfold tcCompositionOk at h; omega

/-- The PGR outlasts more than one TdC presidency; a TC judge outlasts both. -/
theorem term_ordering : tdcPresidentTermYears < pgrTermYears ∧ pgrTermYears < tcJudgeTermYears := by decide

/-! ## Art. 233 — Representante da República -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233 n.º 2 (vigor 2004-07-29).
Within fifteen days of receipt of a regional Assembleia decree (or of publication of a TC decision not finding it
unconstitutional) the Representante signs it or vetoes it by reasoned message. -/
def rrActsOnAssemblyDecree (days : Nat) : Prop := days ≤ 15

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233 n.º 3 (vigor 2004-07-29).
If the regional Assembleia confirms by absolute majority of its members in office, the Representante must sign within
eight days of receipt. -/
def rrMustSignAfterConfirmation (v : Vote) (days : Nat) : Prop := absInOffice v → days ≤ 8

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233 n.º 4 (vigor 2004-07-29).
Within twenty days of receipt of a regional Government decree the Representante signs it or refuses in writing. -/
def rrActsOnGovernmentDecree (days : Nat) : Prop := days ≤ 20

/-- Longest path for an Assembleia decree without TC review: 15 days to veto, then 8 after confirmation. -/
theorem assembly_decree_bound (d1 d2 : Nat) (h1 : rrActsOnAssemblyDecree d1) (v : Vote) (hv : absInOffice v)
    (h2 : rrMustSignAfterConfirmation v d2) : d1 + d2 ≤ 23 := by
  have := h2 hv; unfold rrActsOnAssemblyDecree at h1; omega

end Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P013
