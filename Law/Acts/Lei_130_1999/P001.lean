import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 130/1999 (Estatuto Político-Administrativo da Região Autónoma da Madeira) — batch 001

## Articles formalized
In ctx `anexo`, the consolidated Statute: 15 (electoral circles), 21 (mandate), 22 (powers of
deputies), 23 (immunities), 29 (temporary replacement), 42 (legislature), 43 (legislative session),
49 (internal competence), 50 (plenary and committees), 52 (quorum), 59 (Government programme), 61
(censure motions), 62 (dismissal of the Government), 64 (members of the Government: liability and
immunities), 75 (remuneration of political office holders), 84 (signature and veto), 97 (abstract
review), 99 (preventive review). In ctx `decreto`, the amending text: 19 (only the art. 45 rule it
inserts: limits on initiative), 33 (only the art. 44 rule it inserts: legislative initiative).
Triaged: decreto arts. 20, 34, 40 (same text as anexo arts. 23, 50, 64, formalized there) and 71 (list of epigraphs).

## Modelling choices and readings
* Art. 15 is the rule of before 2006. An observation, not a finding: the database does not mark it
  revoked, and the later law settles the conflict. LO 1/2006 art. 11: «A Assembleia Legislativa da
  Região Autónoma da Madeira é composta por 47 deputados eleitos mediante sufrágio universal,
  directo e secreto, de harmonia com o princípio da representação proporcional, e por um único
  círculo eleitoral, nos termos da presente lei»; art. 169: «Ficam revogados os diplomas que
  disponham em coincidência ou em contrário com o estabelecido na presente lei». `seats` and
  `totalSeats` keep the Statute's text.
* With one single circle, art. 75 n.ºs 16 and 17 lose the distinction between circles that they rest
  on. `meetingDayEntitlement`, `weeklyCircleTransport`, `portoSantoPassageEntitled` and
  `portoSantoAjuda` take the text as written.
* Art. 75 n.º 17: the Porto Santo deputy's ajudas de custo «de acordo com o previsto no n.º 15» are
  read as due on the trips between the islands, at the amount of Government members. The other
  reading also asks for the official mission of n.º 15.
* The «Ministro da República» of the Statute is today the Representante da República, the name that
  LO 1/2006 uses (art. 113).
* Days: periods "de N dias" run consecutively from the day of the event, which is not counted. The
  Statute gives no counting rule, so Código Civil arts. 279 and 296 apply. An act that presupposes
  the event cannot come before it. By art. 279 d), «em caso de dúvida», eight and fifteen days are
  one and two weeks: both counts are written (`DayReading`), for arts. 84 n.ºs 1 and 2 and 99 n.º 2.
  The "15.º dia posterior" of art. 42 n.º 1 is a day, not a period of fifteen days.
* The last day for an act, that 15th day included, passes from a Sunday or holiday to the next
  working day (279 e), `ultimoDia`); art. 99 n.º 2 has its own rule, below. The seven days of art.
  61 n.º 2 and the thirty of art. 29 are not periods for an act and do not pass. The calendar
  (`Law.Prazos.calendario`) has the national holidays; the regional holidays of Madeira and the
  municipal ones are not in it.
* Art. 99 n.º 2: Lei 28/1982 has special rules for the request to the Tribunal Constitucional. Its
  art. 56 n.º 1 says that the periods «são contínuos», and n.º 4 adds «de 2 dias quando os actos
  respeitem a órgão ou entidade sediados fora do continente da República». Whether the two days
  reach this request depends on the reading: n.º 4 speaks of «os mesmos prazos» after n.º 3, which
  names only secções III and IV (`dilacaoLiteral` and `dilacaoAll` in
  `Law/CRP/LeiTribunalConstitucional.lean`). `preventiveRequestOnTime` has the eight days of the
  Statute, without the two days. Their end passes under n.º 2 of art. 56, from a «dia em que o
  Tribunal esteja encerrado» (read as a Saturday, Sunday or holiday; closures for tolerância de
  ponto are not in the calendar).
* "Maioria" of members is strictly more than half. "Maioria absoluta dos deputados em efectividade
  de funções" is strictly more than half of the deputies in office; "maioria absoluta dos deputados
  presentes" (art. 23 n.º 6) is strictly more than half of those present.
* Crimes: "crime doloso a que corresponda pena de prisão cujo limite máximo seja superior a três anos" is
  `Crime.grave`: intentional and maximum penalty above 36 months. Facts left to judgment ("fortes indícios",
  "motivo relevante", "natureza inadiável", "assunto relevante") are Boolean inputs.
* Art. 23 n.º 4 a): "crime referido no n.º 3" is read as the crime description (intentional, maximum penalty above
  three years), without the extra requirement of flagrante delito. The alternative reading (flagrante required too)
  is `deputySuspensionFlagrante`; `suspension_readings_differ` shows the case where they differ.
* Art. 64 n.º 4: for a crime with the penalty "referida nos números anteriores" the Assembly does not decide on
  suspension; the text does not say what happens instead (`GovSuspension.excluded`).
* Art. 75: amounts that the text takes from other laws (salary of ministro, secretário de Estado, subsecretário de
  Estado, ajudas de custo, subsídio de transporte, representation allowance) are parameters. The statute gives no
  rounding rule, so divisions are floor divisions on cents. "Respectivo vencimento" (n.º 9 to 11) is the holder's own
  monthly vencimento (an input). In n.º 16 a) the condition "se residirem em círculo diferente do Funchal" is read as
  governing the whole alínea (transport subsidy and ajudas). "Excedam 5 km" is strictly more than 5000 metres.
  N.º 8 shares the extraordinary pay of the year in proportion to days served, ignoring holders with fewer than 15 days.
* Art. 61 n.º 2: «decorridos sete dias» is seven whole days. They are over at the end of day
  presentation + 7, and the motion may be considered from the next day on.
* Art. 84: the 15-day period of n.º 1 runs from receipt or, if preventive review was requested, from
  publication of the decision that does not find unconstitutionality. No period runs while the
  request is pending, nor after a decision that finds it, when the decree must be vetoed under
  art. 99 n.º 3 (`ReviewState`, `signingStart`).
* D'Hondt (art. 50 n.º 7 and 13): posts are given one at a time to the party with the largest quotient
  seats / (posts already won + 1); the statute does not say how ties are broken, so ties go to the earlier party in the list.

## Findings
None.

## Left out
Art. 15: the number of registered voters is an input. Art. 21: individual suspension or cessation of a mandate.
Art. 22 n.º 1 powers other than h) and n.º 3 have no decidable condition beyond listing them. Art. 50 n.º 2, 3
(composition proportional to party strength) and n.º 5, 9 (cross-reference to art. 36 n.º 1 i) are only partly
encoded. Art. 75 n.º 19 (reference to Lei 4/85) is not encoded. Art. 84 n.º 4 and 97 n.º 1 refer to the Constitution.
-/

namespace Law.Acts.Lei_130_1999.P001

open Law
open Law.Prazos (ccEff ccOpen roll roll_ge roll_self firstFrom_le_of calendario)

/-! ## Helpers (not tied to one article) -/

/-- Day number of the last day for an act that falls on day `n`: a Sunday or holiday passes to the
next working day. Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def ultimoDia (n : Nat) : Nat := roll (ccOpen calendario) n

/-- Strictly more than half. -/
def moreThanHalf (part whole : Nat) : Prop := whole < 2 * part

instance (p w : Nat) : Decidable (moreThanHalf p w) := inferInstanceAs (Decidable (_ < _))

/-- At least a fraction `1/k` (cross-multiplied): `total ≤ k * part`, with at least one supporter. -/
def atLeastFraction (k part total : Nat) : Prop := 0 < part ∧ total ≤ k * part

instance (k p t : Nat) : Decidable (atLeastFraction k p t) := inferInstanceAs (Decidable (_ ∧ _))

/-- A crime with the characteristics repeatedly used by the statute: intentional, with a maximum prison term above
three years (36 months). -/
structure Crime where
  intentional : Bool
  maxPenaltyMonths : Nat
  deriving DecidableEq, Repr

/-- Intentional crime with maximum penalty above three years. -/
def Crime.grave (c : Crime) : Prop := c.intentional = true ∧ 36 < c.maxPenaltyMonths

instance : DecidablePred Crime.grave := fun c => by unfold Crime.grave; infer_instance

/-! ## Art. 15 -/

/-- Seats of a circle: one per 3500 registered voters or fraction above 1750, never fewer than two.
The rule of before 2006: LO 1/2006 arts. 11 and 12 set 47 deputies and a single circle.

Source: Lei 130/1999 [anexo] art. 15 n.º 2 (vigor 2000-06-26). -/
def seats (voters : Nat) : Nat :=
  max 2 (voters / 3500 + (if 1750 < voters % 3500 then 1 else 0))

/-- Each municipality is one electoral circle, so the total is the sum over municipalities. The rule
of before 2006: today the Assembly has 47 deputies, whatever the number of voters (LO 1/2006
art. 11).

Source: Lei 130/1999 [anexo] art. 15 n.º 1 (vigor 2000-06-26). -/
def totalSeats (votersPerMunicipality : List Nat) : Nat :=
  (votersPerMunicipality.map seats).foldl (· + ·) 0

theorem seats_ge_two (v : Nat) : 2 ≤ seats v := by unfold seats; omega

theorem seats_mono (a b : Nat) (h : a ≤ b) : seats a ≤ seats b := by
  unfold seats
  have h1 : a / 3500 ≤ b / 3500 := Nat.div_le_div_right h
  have key : a / 3500 + (if 1750 < a % 3500 then 1 else 0) ≤ b / 3500 + (if 1750 < b % 3500 then 1 else 0) := by
    have ha := Nat.mod_add_div a 3500
    have hb := Nat.mod_add_div b 3500
    have ha' := Nat.mod_lt a (show 3500 > 0 by omega)
    have hb' := Nat.mod_lt b (show 3500 > 0 by omega)
    by_cases c : a / 3500 = b / 3500
    · have : a % 3500 ≤ b % 3500 := by omega
      split <;> split <;> omega
    · have : a / 3500 + 1 ≤ b / 3500 := by omega
      split <;> split <;> omega
  omega

/-- The rounding boundary: 1750 leftover voters give no extra seat, 1751 do. -/
example : seats (3500 + 1750) = 2 ∧ seats (3 * 3500 + 1750) = 3 ∧ seats (3 * 3500 + 1751) = 4 := by decide

/-! ## Art. 21 -/

/-- Source: Lei 130/1999 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The term of office of deputies is four years. -/
def mandateYears : Nat := 4

/-- Source: Lei 130/1999 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A mandate starts at the first meeting after elections and ends when the mandate of the next legislature begins. -/
def mandateActive (firstMeeting nextFirstMeeting d : Date) : Prop :=
  firstMeeting ≤ d ∧ d < nextFirstMeeting

instance (a b c : Date) : Decidable (mandateActive a b c) := inferInstanceAs (Decidable (_ ∧ _))

/-! ## Art. 22 -/

/-- The powers listed in art. 22 n.º 1. -/
inductive Power
  | proposeLegislativeInitiative   -- a)
  | proposeDecree                  -- b)
  | proposeAmendments              -- c)
  | proposeResolutions             -- d)
  | debate                         -- e)
  | requestInformation             -- f)
  | askQuestions                   -- g)
  | requestConstitutionalReview    -- h)
  | otherUnderRegimento            -- i)
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 22 n.º 1, 2 (vigor 1900-01-01). A power is exercised by at least one deputy, except the request to the Constitutional Court (h), which needs at least a tenth of the deputies. -/
def canExercise (p : Power) (supporters totalDeputies : Nat) : Prop :=
  match p with
  | .requestConstitutionalReview => atLeastFraction 10 supporters totalDeputies
  | _ => 0 < supporters

instance (p : Power) (s t : Nat) : Decidable (canExercise p s t) := by
  unfold canExercise; split <;> infer_instance

/-- With the 47 deputies of LO 1/2006, 5 can request review (5 ≥ 4.7) but 4 cannot. -/
example : canExercise .requestConstitutionalReview 5 47 ∧
    ¬ canExercise .requestConstitutionalReview 4 47 := by decide

/-! ## Art. 23 -/

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 1 (vigor 1900-01-01). A deputy is not answerable (civilly, criminally, disciplinarily) for votes and opinions given in the exercise of functions. -/
def deputyAnswerable (votesOrOpinionInFunctions : Bool) : Prop := votesOrOpinionInFunctions = false

/-- Capacity in which a person is heard. -/
inductive Hearing
  | declarant
  | defendant
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 2 (vigor 1900-01-01). A deputy may be heard (as declarant or defendant) only with the Assembly's authorisation. -/
def deputyHearingAllowed (authorised : Bool) : Prop := authorised = true

instance (b : Bool) : Decidable (deputyHearingAllowed b) := by unfold deputyHearingAllowed; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The authorisation is obligatory for a defendant when there are strong indications of a grave crime. -/
def deputyAuthorisationObligatory (h : Hearing) (c : Crime) (strongIndications : Bool) : Prop :=
  h = .defendant ∧ strongIndications = true ∧ c.grave

instance (h : Hearing) (c : Crime) (s : Bool) : Decidable (deputyAuthorisationObligatory h c s) := by
  unfold deputyAuthorisationObligatory; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 3 (vigor 1900-01-01). A deputy may be detained or arrested only with authorisation, unless for a grave crime in flagrante delito. -/
def deputyDetentionAllowed (c : Crime) (flagrante authorised : Bool) : Prop :=
  authorised = true ∨ (c.grave ∧ flagrante = true)

instance (c : Crime) (f a : Bool) : Decidable (deputyDetentionAllowed c f a) := by
  unfold deputyDetentionAllowed; infer_instance

/-- Outcome of the Assembly's decision on suspension after definitive accusation. -/
inductive SuspensionRule
  | mandatory
  | assemblyDecides
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 4 (vigor 1900-01-01). After definitive accusation, suspension is mandatory for a grave crime; otherwise the Assembly decides. Reading: "crime referido no n.º 3" is the crime description only. -/
def deputySuspension (c : Crime) : SuspensionRule :=
  if c.grave then .mandatory else .assemblyDecides

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Alternative reading: the "crime referido no n.º 3" also requires flagrante delito. -/
def deputySuspensionFlagrante (c : Crime) (flagrante : Bool) : SuspensionRule :=
  if c.grave ∧ flagrante = true then .mandatory else .assemblyDecides

/-- The two readings of n.º 4 a) differ exactly for a grave crime without flagrante delito. -/
theorem suspension_readings_differ :
    deputySuspension ⟨true, 37⟩ = .mandatory ∧ deputySuspensionFlagrante ⟨true, 37⟩ false = .assemblyDecides := by
  decide

theorem suspension_readings_agree_when_flagrante (c : Crime) :
    deputySuspensionFlagrante c true = deputySuspension c := by
  unfold deputySuspensionFlagrante deputySuspension; simp

/-- Source: Lei 130/1999 [anexo] art. 23 n.º 5, 6 (vigor 1900-01-01). Requests come from the competent judge to the President of the Assembly; decisions by secret ballot, after committee opinion, by absolute majority of the deputies present. -/
def authorisationDecisionValid (requestedByJudge secret committeeOpinion : Bool) (yes present : Nat) : Prop :=
  requestedByJudge = true ∧ secret = true ∧ committeeOpinion = true ∧ moreThanHalf yes present

instance (a b c : Bool) (y p : Nat) : Decidable (authorisationDecisionValid a b c y p) := by
  unfold authorisationDecisionValid; infer_instance

/-- A declarant can always be refused; the obligation exists only for a defendant. -/
theorem declarant_never_obligatory (c : Crime) (s : Bool) : ¬ deputyAuthorisationObligatory .declarant c s := by
  simp [deputyAuthorisationObligatory]

/-! ## Art. 29 -/

/-- Source: Lei 130/1999 [anexo] art. 29 (vigor 1900-01-01). A deputy may ask the President for replacement, for a relevant reason, one or more times, each period at least 30 days. -/
def replacementRequestValid (relevantReason : Bool) (periodsInDays : List Nat) : Prop :=
  relevantReason = true ∧ ∀ p ∈ periodsInDays, 30 ≤ p

instance (r : Bool) (l : List Nat) : Decidable (replacementRequestValid r l) := by
  unfold replacementRequestValid; infer_instance

/-! ## Art. 42, 43 -/

/-- Source: Lei 130/1999 [anexo] art. 42 n.º 1 (vigor 1900-01-01). The Assembly meets by right up to
the 15th day after the election results are tallied, and not before that. -/
def firstMeetingOnTime (resultsTallied firstMeeting : Date) : Prop :=
  resultsTallied.toDays ≤ firstMeeting.toDays ∧
    firstMeeting.toDays ≤ ultimoDia (resultsTallied.toDays + 15)

instance (a b : Date) : Decidable (firstMeetingOnTime a b) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The 15th day after 10 April 2026 is Saturday, 25 April, a holiday: it goes to Monday. -/
example : firstMeetingOnTime ⟨2026, 4, 10⟩ ⟨2026, 4, 27⟩ ∧
    ¬ firstMeetingOnTime ⟨2026, 4, 10⟩ ⟨2026, 4, 28⟩ := by
  decide +kernel

/-- Source: Lei 130/1999 [anexo] art. 42 n.º 2 (vigor 1900-01-01). A legislature lasts four legislative sessions. -/
def legislatureSessions : Nat := 4

/-- Source: Lei 130/1999 [anexo] art. 43 n.º 1 (vigor 1900-01-01). Every legislative session after the first starts on 1 October and lasts one year. -/
def sessionStart (year : Nat) : Date := ⟨year, 10, 1⟩

/-- Source: Lei 130/1999 [anexo] art. 43 n.º 2 (vigor 1900-01-01). The ordinary plenary period is 1 October to 31 July of the following year. -/
def inOrdinaryPeriod (d : Date) : Prop := 10 ≤ d.m ∨ d.m ≤ 7

instance (d : Date) : Decidable (inOrdinaryPeriod d) := inferInstanceAs (Decidable (_ ∨ _))

/-- Source: Lei 130/1999 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Outside the ordinary period the President convenes the plenary on the initiative of the President or Permanent Committee, of a third of the deputies, or at the Government's request. -/
def extraordinaryPlenaryValid (d : Date) (convenedByPresident presidentOrPermanentInitiative governmentRequest : Bool)
    (supporters totalDeputies : Nat) : Prop :=
  ¬ inOrdinaryPeriod d ∧ convenedByPresident = true ∧
    (presidentOrPermanentInitiative = true ∨ atLeastFraction 3 supporters totalDeputies ∨ governmentRequest = true)

instance (d : Date) (a b c : Bool) (s t : Nat) : Decidable (extraordinaryPlenaryValid d a b c s t) := by
  unfold extraordinaryPlenaryValid; infer_instance

/-- With valid months, the recess is exactly August and September. -/
theorem recess_is_august_september (d : Date) (h1 : 1 ≤ d.m) (h2 : d.m ≤ 12) :
    ¬ inOrdinaryPeriod d ↔ d.m = 8 ∨ d.m = 9 := by
  unfold inOrdinaryPeriod; omega

/-! ## Art. 44 (inserted by decreto art. 33) and art. 45 (inserted by decreto art. 19) -/

/-- Holders of legislative initiative. -/
inductive Initiator
  | deputy
  | parliamentaryGroup
  | regionalGovernment
  | citizensGroup
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [decreto] art. 33 (vigor 1900-01-01). Initiative (art. 44 n.º 1) belongs to deputies, groups, the Government, and citizens' groups under the conditions of a regional legislative decree. -/
def hasInitiative (i : Initiator) (citizensConditionsMet : Bool) : Prop :=
  match i with
  | .citizensGroup => citizensConditionsMet = true
  | _ => True

instance (i : Initiator) (b : Bool) : Decidable (hasInitiative i b) := by
  unfold hasInitiative; split <;> infer_instance

/-- Form of an originating initiative. -/
inductive InitiativeForm
  | projecto
  | proposta
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [decreto] art. 33 (vigor 1900-01-01). Art. 44 n.º 2: an initiative by deputies is a "projecto", by the Government a "proposta"; the text states nothing for groups or citizens. -/
def formOf : Initiator → Option InitiativeForm
  | .deputy => some .projecto
  | .regionalGovernment => some .proposta
  | _ => none

/-- Source: Lei 130/1999 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Art. 45 n.º 1: deputies may not present decree projects or amendments increasing expenditure or reducing revenue foreseen in the Budget. -/
def deputyInitiativeAdmissible (increasesExpense reducesRevenue : Bool) : Prop :=
  ¬ (increasesExpense = true ∨ reducesRevenue = true)

instance (a b : Bool) : Decidable (deputyInitiativeAdmissible a b) := by
  unfold deputyInitiativeAdmissible; infer_instance

/-- Source: Lei 130/1999 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Art. 45 n.º 2: projects and proposals definitively rejected cannot be renewed in the same legislative session. -/
def renewalAllowed (definitivelyRejected sameSession : Bool) : Prop :=
  ¬ (definitivelyRejected = true ∧ sameSession = true)

instance (a b : Bool) : Decidable (renewalAllowed a b) := by
  unfold renewalAllowed; infer_instance

/-! ## Art. 49 -/

/-- Source: Lei 130/1999 [anexo] art. 49 c) (vigor 1900-01-01). The President and other Mesa members are elected by absolute majority of the deputies in office. -/
def mesaElected (votes deputiesInOffice : Nat) : Prop := moreThanHalf votes deputiesInOffice

instance (v d : Nat) : Decidable (mesaElected v d) := inferInstanceAs (Decidable (moreThanHalf v d))

/-- Source: Lei 130/1999 [anexo] art. 49 d) (vigor 1900-01-01). Three vice-presidents, two proposed by the largest group and one by the second largest, in separate lists. -/
def vicePresidentsValid (fromLargest fromSecond : Nat) (separateLists : Bool) : Prop :=
  fromLargest = 2 ∧ fromSecond = 1 ∧ separateLists = true

instance (a b : Nat) (c : Bool) : Decidable (vicePresidentsValid a b c) := by
  unfold vicePresidentsValid; infer_instance

/-! ## Art. 50 -/

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 4 (vigor 1900-01-01). A committee functions validly with a majority of its members present. -/
def committeeQuorum (present members : Nat) : Prop := moreThanHalf present members

instance (p m : Nat) : Decidable (committeeQuorum p m) := inferInstanceAs (Decidable (moreThanHalf p m))

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 5 (vigor 1900-01-01). Government members must attend a committee when it requests their participation. -/
def governmentMemberMustAttend (requestedByCommittee : Bool) : Prop := requestedByCommittee = true

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 6 (vigor 1900-01-01). Testimony may be given in writing if the witness does not live in the Region. -/
def writtenTestimonyAllowed (livesInRegion : Bool) : Prop := livesInRegion = false

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 8 (vigor 1900-01-01). Committees may meet outside the plenary period for urgent ("inadiável") matters. -/
def committeeExtraordinaryMeetingAllowed (d : Date) (urgentMatter : Bool) : Prop :=
  ¬ inOrdinaryPeriod d ∧ urgentMatter = true

instance (d : Date) (b : Bool) : Decidable (committeeExtraordinaryMeetingAllowed d b) := by
  unfold committeeExtraordinaryMeetingAllowed; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 10 (vigor 1900-01-01). Plenary meetings are public; committee meetings may or may not be (no rule). -/
def plenaryMustBePublic : Bool := true

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 14 (vigor 1900-01-01). An inquiry committee is obligatory when a fifth of the deputies in office request it, at most one per deputy per session: requesters who already used their request in the session do not count. -/
def inquiryCommitteeObligatory (requesters alreadyUsedThisSession deputiesInOffice : Nat) : Prop :=
  atLeastFraction 5 (requesters - alreadyUsedThisSession) deputiesInOffice

instance (r u d : Nat) : Decidable (inquiryCommitteeObligatory r u d) := by
  unfold inquiryCommitteeObligatory; infer_instance

/-- Index of the party with the largest D'Hondt quotient (ties to the earlier party). -/
def bestIdx (seats alloc : List Nat) : Nat :=
  (List.range seats.length).foldl
    (fun b i => if seats[b]! * (alloc[i]! + 1) < seats[i]! * (alloc[b]! + 1) then i else b) 0

/-- One D'Hondt step: the next post goes to the party with the largest quotient. -/
def dhondtStep (seats alloc : List Nat) : List Nat :=
  let i := bestIdx seats alloc
  alloc.set i (alloc[i]! + 1)

/-- Source: Lei 130/1999 [anexo] art. 50 n.º 7, 13 (vigor 1900-01-01). Committee chairs (permanent: n.º 7; non-permanent, per session: n.º 13) are shared among parties in proportion to deputies by D'Hondt's highest average. -/
def dhondt (seats : List Nat) : Nat → List Nat
  | 0 => seats.map (fun _ => 0)
  | n + 1 => dhondtStep seats (dhondt seats n)

theorem dhondt_length (seats : List Nat) (n : Nat) : (dhondt seats n).length = seats.length := by
  induction n with
  | zero => simp [dhondt]
  | succ n ih => simp [dhondt, dhondtStep, List.length_set, ih]

/-- Seats 5/3/2 and five chairs: quotients give 3/1/1. -/
example : dhondt [5, 3, 2] 5 = [3, 1, 1] := by decide
/-- Ties go to the earlier party (the statute is silent). -/
example : dhondt [1, 1] 1 = [1, 0] := by decide

/-! ## Art. 52 -/

/-- Source: Lei 130/1999 [anexo] art. 52 (vigor 1900-01-01). The plenary is constituted when a majority of its members is present. -/
def plenaryConstituted (present members : Nat) : Prop := moreThanHalf present members

instance (p m : Nat) : Decidable (plenaryConstituted p m) := inferInstanceAs (Decidable (moreThanHalf p m))

/-! ## Art. 59, 61, 62 -/

/-- Source: Lei 130/1999 [anexo] art. 59 n.º 1 (vigor 1900-01-01). The Government programme is
presented within 30 days of the President of the Government taking office, not before it, and as a
confidence motion. -/
def programmeOnTime (taking presented : Date) (asConfidenceMotion : Bool) : Prop :=
  taking.toDays ≤ presented.toDays ∧ presented.toDays ≤ ultimoDia (taking.toDays + 30) ∧
    asConfidenceMotion = true

instance (a b : Date) (c : Bool) : Decidable (programmeOnTime a b c) := by
  unfold programmeOnTime; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 59 n.º 2 (vigor 1900-01-01). If the plenary is not in operation, the President must convene it. -/
def presidentMustConvene (plenaryInOperation : Bool) : Prop := plenaryInOperation = false

/-- Source: Lei 130/1999 [anexo] art. 61 n.ºs 1, 2 (vigor 1900-01-01). A censure motion is moved by
parliamentary groups and may not be considered before seven days have elapsed since its
presentation. -/
def censureMayBeConsidered (presented today : Date) (byParliamentaryGroups : Bool) : Prop :=
  byParliamentaryGroups = true ∧ presented.toDays + 7 < today.toDays

/-- The first day on which the motion may be considered is the eighth after its presentation. -/
theorem censure_from_eighth_day (presented today : Date) :
    censureMayBeConsidered presented today true ↔ presented.toDays + 8 ≤ today.toDays := by
  simp only [censureMayBeConsidered, true_and]
  omega

instance (a b : Date) (c : Bool) : Decidable (censureMayBeConsidered a b c) := by
  unfold censureMayBeConsidered; infer_instance

/-- A past censure motion. -/
structure Motion where
  session : Nat
  approved : Bool
  subscribers : List Nat
  deriving Repr

/-- Source: Lei 130/1999 [anexo] art. 61 n.º 3 (vigor 1900-01-01). Subscribers of a motion that was not approved cannot present another in the same legislative session. -/
def mayPresentCensure (deputy session : Nat) (history : List Motion) : Prop :=
  ¬ ∃ m ∈ history, m.session = session ∧ m.approved = false ∧ deputy ∈ m.subscribers

instance (d s : Nat) (h : List Motion) : Decidable (mayPresentCensure d s h) := by
  unfold mayPresentCensure; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 62 n.º 1 (vigor 1900-01-01). The Government is dismissed by new legislature, President's resignation request, death or lasting incapacity of the President, or censure approved by absolute majority of deputies in office. -/
def governmentDismissed (newLegislature resignationRequest deathOrIncapacity : Bool) (censureVotes deputiesInOffice : Nat) : Prop :=
  newLegislature = true ∨ resignationRequest = true ∨ deathOrIncapacity = true ∨ moreThanHalf censureVotes deputiesInOffice

instance (a b c : Bool) (v d : Nat) : Decidable (governmentDismissed a b c v d) := by
  unfold governmentDismissed; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 62 n.º 2 (vigor 1900-01-01). After dismissal the outgoing members stay in office until the new government takes office. -/
def membersRemainInOffice (dismissed newGovernmentInOffice : Bool) : Prop :=
  dismissed = true ∧ newGovernmentInOffice = false

instance (a b : Bool) : Decidable (membersRemainInOffice a b) := by
  unfold membersRemainInOffice; infer_instance

/-- A censure motion needs strictly more than half of the deputies in office: exactly half is not enough. -/
example : ¬ governmentDismissed false false false 24 48 ∧ governmentDismissed false false false 25 48 := by decide

/-! ## Art. 64 -/

/-- Source: Lei 130/1999 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Members of the Government are civilly and criminally liable for acts they practise or legalise. -/
def govMemberLiable (practisedOrLegalisedAct : Bool) : Prop := practisedOrLegalisedAct = true

/-- Roles in which a member of the Government may be called. -/
inductive GovRole
  | juror
  | expert
  | witness
  | declarant
  | defendant
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Authorisation is needed for any role, except for a defendant arrested in flagrante delito or with strong indications of a grave crime. -/
def govRoleAllowed (r : GovRole) (c : Crime) (arrestedInFlagrante strongIndications authorised : Bool) : Prop :=
  authorised = true ∨ (r = .defendant ∧ (arrestedInFlagrante = true ∨ (strongIndications = true ∧ c.grave)))

instance (r : GovRole) (c : Crime) (a b d : Bool) : Decidable (govRoleAllowed r c a b d) := by
  unfold govRoleAllowed; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Detention of a Government member needs authorisation, unless for a grave crime in flagrante delito. -/
def govDetentionAllowed (c : Crime) (flagrante authorised : Bool) : Prop :=
  authorised = true ∨ (c.grave ∧ flagrante = true)

instance (c : Crime) (f a : Bool) : Decidable (govDetentionAllowed c f a) := by
  unfold govDetentionAllowed; infer_instance

/-- Who decides on suspension of a Government member after definitive accusation. -/
inductive GovSuspension
  | assemblyDecides
  | excluded   -- grave crime: the Assembly does not decide; the text says no more
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 64 n.º 4 (vigor 1900-01-01). The Assembly decides on suspension, except for a crime with the penalty referred to above. -/
def govSuspension (c : Crime) : GovSuspension :=
  if c.grave then .excluded else .assemblyDecides

/-- Difference with deputies: a defendant Government member with strong indications of a grave crime needs no authorisation, whereas a deputy still needs one (which must be granted). -/
theorem gov_vs_deputy_defendant :
    govRoleAllowed .defendant ⟨true, 48⟩ false true false ∧
    ¬ deputyHearingAllowed false ∧ deputyAuthorisationObligatory .defendant ⟨true, 48⟩ true := by
  decide

/-! ## Art. 75 -/

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 3 (vigor 1900-01-01). The Presidents of the Assembly and of the Government are paid as a minister. -/
def presidentPay (ministerPay : Cents) : Cents := ministerPay

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 4 (vigor 1900-01-01). A deputy's monthly pay is 75% of the President of the Assembly's (floor, in cents). -/
def deputyMonthlyPay (assemblyPresidentPay : Cents) : Cents := 75 * assemblyPresidentPay / 100

/-- Half of the sum of two amounts (floor). -/
def halfSum (a b : Cents) : Cents := (a + b) / 2

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 5 (vigor 1900-01-01). A vice-president of the Government earns half the sum of the pay of the President and of a regional secretary; likewise for representation allowances. -/
def vicePresidentGovPay (presidentAmount secretaryAmount : Cents) : Cents := halfSum presidentAmount secretaryAmount

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 6 (vigor 1900-01-01). Regional secretaries are paid as secretários de Estado, regional undersecretaries as subsecretários de Estado. -/
def regionalSecretaryPay (stateSecretaryPay : Cents) : Cents := stateSecretaryPay

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 7 (vigor 1900-01-01). Extraordinary pay equal to the monthly pay in June and November. -/
def extraordinaryPay (month : Nat) (monthly : Cents) : Cents :=
  if month = 6 ∨ month = 11 then monthly else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 8 (vigor 1900-01-01). Extraordinary pay split among successive holders in proportion to days served; holders with fewer than 15 days are disregarded. -/
def extraordinaryShare (total : Cents) (daysServed : List Nat) (i : Nat) : Cents :=
  let sum : Nat := (daysServed.filter (fun d => 15 ≤ d)).foldl (· + ·) 0
  if 15 ≤ daysServed[i]! then total * (daysServed[i]! : Int) / (sum : Int) else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 9 (vigor 1900-01-01). Vice-presidents of the Assembly receive a monthly allowance of a third of their pay. -/
def viceChairAllowance (pay : Cents) : Cents := pay / 3

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 10 (vigor 1900-01-01). Presidents of parliamentary groups (or substitutes) receive a quarter of their pay. -/
def groupLeaderAllowance (pay : Cents) : Cents := pay / 4

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 11 (vigor 1900-01-01). Secretaries of the Mesa receive a fifth of their pay. -/
def secretaryAllowance (pay : Cents) : Cents := pay / 5

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 12 (vigor 1900-01-01). Vice-secretaries in effective service receive 1/30 per day of the secretaries' allowance. -/
def viceSecretaryAllowance (secretaryAmount : Cents) (effectiveDays : Nat) : Cents :=
  secretaryAmount * (effectiveDays : Int) / 30

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 13 (vigor 1900-01-01). The allowances of n.º 9 to 11 count towards the June and November extraordinary pay (that of n.º 12 does not). -/
def extraordinaryBase (pay allowanceN9to11 : Cents) : Cents := pay + allowanceN9to11

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 14, 15 (vigor 1900-01-01). Outside the island on official mission, officials and deputies receive the ajudas de custo fixed by law for Government members. -/
def outsideIslandAjuda (officialMission : Bool) (ajudaFixedByLaw : Cents) : Cents :=
  if officialMission then ajudaFixedByLaw else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 16 a) (vigor 1900-01-01). For deputies living outside Funchal: per meeting day, the transport subsidy plus 10% (one meal) or 20% (two meals) of the Government daily ajuda. -/
def meetingDayEntitlement (residesOutsideFunchal : Bool) (meals : Nat) (transportSubsidy dailyAjuda : Cents) : Cents :=
  if residesOutsideFunchal then
    transportSubsidy + (if meals = 1 then dailyAjuda * 10 / 100 else if meals = 2 then dailyAjuda * 20 / 100 else 0)
  else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 16 b) (vigor 1900-01-01). Once a week, a transport subsidy between residence and the elected circle, if living in a different circle. -/
def weeklyCircleTransport (residesInOtherCircle : Bool) (transportSubsidy : Cents) : Cents :=
  if residesInOtherCircle then transportSubsidy else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 16 c) (vigor 1900-01-01). Full Government ajudas on official mission when the distance from residence to workplace exceeds 5 km. -/
def missionAjuda (distanceMetres : Nat) (ajudaGovernment : Cents) : Cents :=
  if 5000 < distanceMetres then ajudaGovernment else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 17 (vigor 1900-01-01). The deputy for Porto Santo is entitled to an air or sea passage Porto Santo - Madeira on official requisition when necessary. -/
def portoSantoPassageEntitled (electedForPortoSanto officialRequisition necessary : Bool) : Prop :=
  electedForPortoSanto = true ∧ officialRequisition = true ∧ necessary = true

/-- The same deputy's ajudas de custo, those of n.º 15 (the amount of Government members), on a trip
between the two islands.

Source: Lei 130/1999 [anexo] art. 75 n.º 17 (vigor 1900-01-01). -/
def portoSantoAjuda (electedForPortoSanto betweenIslands : Bool)
    (ajudaGovernment : Cents) : Cents :=
  if electedForPortoSanto && betweenIslands then ajudaGovernment else 0

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 18 (vigor 1900-01-01). Time in regional political office adds to time as office holder in sovereign bodies. -/
def politicalOfficeDays (regionalDays sovereignDays : Nat) : Nat := regionalDays + sovereignDays

/-- Source: Lei 130/1999 [anexo] art. 75 n.º 20 (vigor 1900-01-01). The remuneration regime may not harm acquired rights: a new amount is acceptable only if not below the acquired one. -/
def respectsAcquiredRights (acquired new : Cents) : Prop := acquired ≤ new

instance (a b : Cents) : Decidable (respectsAcquiredRights a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- A holder with fewer than 15 days gets no share. -/
theorem short_tenure_no_share (total : Cents) (days : List Nat) (i : Nat) (h : days[i]! < 15) :
    extraordinaryShare total days i = 0 := by
  unfold extraordinaryShare; rw [if_neg (by omega)]

/-- A sole holder of at least 15 days receives the whole amount. -/
theorem sole_holder_gets_all (total : Cents) (d : Nat) (h : 15 ≤ d) : extraordinaryShare total [d] 0 = total := by
  unfold extraordinaryShare
  have hd : (d : Int) ≠ 0 := by omega
  simp [h, Int.mul_ediv_cancel _ hd]

/-- Two holders, 200 days and 165 days: shares are proportional (10 000 split as 5479 and 4520, floor). -/
example : extraordinaryShare 10000 [200, 165] 0 = 5479 ∧ extraordinaryShare 10000 [200, 165] 1 = 4520 := by decide

/-- A 10-day holder is ignored and the others share all. -/
example : extraordinaryShare 10000 [350, 10, 5] 0 = 10000 ∧ extraordinaryShare 10000 [350, 10, 5] 1 = 0 := by decide

/-- A vice-secretary in service all 31 days of a month would receive more than a secretary's allowance
(reading dependent: n.º 12 says "por dia" of effective service, not of calendar days). -/
theorem vice_secretary_can_exceed_secretary : viceSecretaryAllowance 3000 31 > 3000 := by decide

/-- The extraordinary pay is zero outside June and November. -/
theorem no_extraordinary_other_months (m : Nat) (pay : Cents) (h6 : m ≠ 6) (h11 : m ≠ 11) :
    extraordinaryPay m pay = 0 := by
  unfold extraordinaryPay; simp [h6, h11]

/-- Deputies below the 5 km limit get nothing for the mission ajuda; exactly 5 km is not enough. -/
example : missionAjuda 5000 100 = 0 ∧ missionAjuda 5001 100 = 100 := by decide

/-! ## Art. 84 -/

/-- How "oito dias" and "15 dias" are counted: to the letter, or as one and two weeks. -/
inductive DayReading | literal | weeks
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 279 d) (vigor 1900-01-01), for `.weeks`. Length in days of a
period that the law sets as `days`. -/
def periodLength : DayReading → Nat → Nat
  | .literal, days => days
  | .weeks, days => ccEff days

/-- State of the preventive review of a decree (art. 99) on the day considered. All but
`notRequested` suppose a request in time (`preventiveRequestOnTime`); a late one counts as
`notRequested`. -/
inductive ReviewState
  | notRequested
  | pending
  | notUnconstitutional (published : Date)
  | unconstitutional
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The day from which the 15 days
are counted; `none` if no period is running. -/
def signingStart (received : Date) : ReviewState → Option Date
  | .notRequested => some received
  | .notUnconstitutional published => some published
  | .pending | .unconstitutional => none

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The Minister of the Republic
signs or vetoes an Assembly decree within the 15 days. While no period runs no day is in time; the
veto that art. 99 n.º 3 requires is not under this number (`mustVetoAndReturn`). -/
def signOrVetoOnTime (l : DayReading) (received : Date) (s : ReviewState) (acted : Date) : Prop :=
  match signingStart received s with
  | none => False
  | some start => received.toDays ≤ start.toDays ∧ start.toDays ≤ acted.toDays ∧
      acted.toDays ≤ ultimoDia (start.toDays + periodLength l 15)

instance (l : DayReading) (r : Date) (s : ReviewState) (a : Date) :
    Decidable (signOrVetoOnTime l r s a) := by
  unfold signOrVetoOnTime
  split <;> infer_instance

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The Minister signs the decree or
vetoes it, asking for a new appreciation «em mensagem fundamentada». -/
inductive MinisterAct
  | signs
  | vetoes (reasonedMessage : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The act is in time and, if it
is a veto, has a reasoned message. -/
def signOrVetoValid (l : DayReading) (received : Date) (s : ReviewState) (acted : Date)
    (act : MinisterAct) : Prop :=
  signOrVetoOnTime l received s acted ∧ act ≠ .vetoes false

theorem veto_without_message_invalid (l : DayReading) (received acted : Date) (s : ReviewState) :
    ¬ signOrVetoValid l received s acted (.vetoes false) := by
  simp [signOrVetoValid]

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The Minister has let the 15 days
go by. -/
def signingPeriodOver (l : DayReading) (received : Date) (s : ReviewState) (today : Date) : Prop :=
  match signingStart received s with
  | none => False
  | some start => ultimoDia (start.toDays + periodLength l 15) < today.toDays

/-- The 15th day after Monday, 16 November 2026, is the holiday of 1 December. -/
example : signOrVetoOnTime .literal ⟨2026, 11, 16⟩ .notRequested ⟨2026, 12, 2⟩ ∧
    ¬ signOrVetoOnTime .literal ⟨2026, 11, 16⟩ .notRequested ⟨2026, 12, 3⟩ := by
  decide +kernel

/-- While the Tribunal has not decided, the Minister is never late. -/
theorem pending_never_over (l : DayReading) (received today : Date) :
    ¬ signingPeriodOver l received .pending today := by
  simp [signingPeriodOver, signingStart]

/-- An act before the decree was received is never in time. -/
theorem act_before_receipt_not_on_time (l : DayReading) (received acted : Date) (s : ReviewState)
    (h : acted.toDays < received.toDays) : ¬ signOrVetoOnTime l received s acted := by
  unfold signOrVetoOnTime
  split
  · exact id
  · omega

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 2 (vigor 1900-01-01). The Assembly confirmed the vetoed
decree by absolute majority of the deputies in office, and the Minister signed it within eight days
of receiving it again. -/
def mustSignAfterConfirmation (l : DayReading) (confirmationVotes deputiesInOffice : Nat)
    (reReceived signed : Date) : Prop :=
  moreThanHalf confirmationVotes deputiesInOffice ∧ reReceived.toDays ≤ signed.toDays ∧
    signed.toDays ≤ ultimoDia (reReceived.toDays + periodLength l 8)

instance (l : DayReading) (v d : Nat) (r s : Date) :
    Decidable (mustSignAfterConfirmation l v d r s) := by
  unfold mustSignAfterConfirmation; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 84 n.º 3 (vigor 1900-01-01). A Government decree must be
signed or refused (in writing, to the Government) within 20 days of receipt. -/
def governmentDecreeActedOnTime (received acted : Date)
    (refusalCommunicatedInWriting refused : Bool) : Prop :=
  received.toDays ≤ acted.toDays ∧ acted.toDays ≤ ultimoDia (received.toDays + 20) ∧
    (refused = true → refusalCommunicatedInWriting = true)

instance (r a : Date) (w f : Bool) : Decidable (governmentDecreeActedOnTime r a w f) := by
  unfold governmentDecreeActedOnTime; infer_instance

/-! ## Art. 97 -/

/-- Kinds of norm that can be challenged. -/
inductive Target
  | anyNorm
  | regionalDiploma
  | sovereignDiploma
  deriving DecidableEq, Repr

/-- Grounds of challenge. -/
inductive Ground
  | violatesRegionRights          -- unconstitutionality (a)
  | violatesStatuteOrGeneralLaw   -- illegality (b)
  | violatesStatuteRights         -- illegality of sovereign diploma (c)
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 97 n.º 1 (vigor 1900-01-01). Matching of target and ground: a) any norm / violation of the Region's rights; b) regional diploma / violation of the Statute or general law; c) sovereign diploma / violation of the Region's rights in the Statute. -/
def groundAdmitted : Target → Ground → Bool
  | .anyNorm, .violatesRegionRights => true
  | .regionalDiploma, .violatesStatuteOrGeneralLaw => true
  | .sovereignDiploma, .violatesStatuteRights => true
  | _, _ => false

/-- Who may request abstract review. -/
inductive Requester
  | ministerOfTheRepublic
  | assembly
  | assemblyPresident
  | governmentPresident
  | deputies
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 97 n.º 2 (vigor 1900-01-01). Standing: the Minister, the Assembly, its President, the Government's President, or a tenth of the deputies. -/
def mayRequestReview (r : Requester) (supporters totalDeputies : Nat) : Prop :=
  match r with
  | .deputies => atLeastFraction 10 supporters totalDeputies
  | _ => True

instance (r : Requester) (s t : Nat) : Decidable (mayRequestReview r s t) := by
  unfold mayRequestReview; split <;> infer_instance

/-- The same one-tenth threshold as in art. 22 n.º 2. -/
theorem review_threshold_matches_art22 (s t : Nat) :
    mayRequestReview .deputies s t ↔ canExercise .requestConstitutionalReview s t := Iff.rfl

/-! ## Art. 99 -/

/-- Source: Lei 130/1999 [anexo] art. 99 n.ºs 1, 2 (vigor 1900-01-01). The Minister may request
preventive review of a decree sent for signature, within eight days of receipt.
Source: Lei 28/1982 [corpo] art. 56 n.º 2 (vigor 1998-02-27). An end on a day the Tribunal is
closed passes to the next working day. -/
def preventiveRequestOnTime (l : DayReading) (received requested : Date) : Prop :=
  received.toDays ≤ requested.toDays ∧
    requested.toDays ≤ roll calendario.opn (received.toDays + periodLength l 8)

instance (l : DayReading) (a b : Date) : Decidable (preventiveRequestOnTime l a b) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The 8th day after Friday, 20 November 2026, is a Saturday: the request of Monday is in time. -/
example : preventiveRequestOnTime .literal ⟨2026, 11, 20⟩ ⟨2026, 11, 30⟩ ∧
    ¬ preventiveRequestOnTime .literal ⟨2026, 11, 20⟩ ⟨2026, 12, 1⟩ := by
  decide +kernel

/-- The two counts differ when the seventh day is a working day: a request on the eighth is in time
to the letter, and late if the eight days are one week. This is without the two days of Lei 28/1982
art. 56 n.º 4: if they are added, that day is in time in both counts. -/
theorem readings_differ_if_seventh_day_open (received requested : Date)
    (ho : calendario.opn (received.toDays + 7) = true)
    (h : requested.toDays = received.toDays + 8) :
    preventiveRequestOnTime .literal received requested ∧
      ¬ preventiveRequestOnTime .weeks received requested := by
  have h7 : roll calendario.opn (received.toDays + 7) = received.toDays + 7 := roll_self _ _ ho
  have h8 := roll_ge calendario.opn (received.toDays + 8)
  simp only [preventiveRequestOnTime, periodLength, ccEff, h]
  simp [h7]
  omega

/-- Source: Lei 130/1999 [anexo] art. 99 n.º 3 (vigor 1900-01-01). If the Court finds a norm unconstitutional the Minister must veto and return the decree to the Assembly. -/
def mustVetoAndReturn (courtFoundUnconstitutional : Bool) : Prop := courtFoundUnconstitutional = true

/-- Source: Lei 130/1999 [anexo] art. 99 n.º 4 (vigor 1900-01-01). The decree may not be promulgated or signed until the Assembly removes the unconstitutional norm. -/
def mayBeSigned (courtFoundUnconstitutional normExpunged : Bool) : Prop :=
  courtFoundUnconstitutional = false ∨ normExpunged = true

instance (a b : Bool) : Decidable (mayBeSigned a b) := by
  unfold mayBeSigned; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 99 n.º 5 (vigor 1900-01-01). A reformulated decree may be sent again to preventive review for any of its norms. -/
def mayRequestAgain (reformulated : Bool) : Prop := reformulated = true

/-- In either count, a request in time (art. 99 n.º 2) comes while the Minister can still sign or
veto (art. 84 n.º 1): both periods run from receipt. The day `k` is a working day between the 8th
and the 14th, which bounds how far the end of the eight days can pass. -/
theorem request_window_inside_signing_window_of_open_day (l : DayReading) (received d : Date)
    (k : Nat) (hk : received.toDays + 8 ≤ k) (hk' : k ≤ received.toDays + 14)
    (ho : calendario.opn k = true) (h : preventiveRequestOnTime l received d) :
    signOrVetoOnTime l received .notRequested d := by
  have h8 : periodLength l 8 ≤ 8 := by cases l <;> decide
  have h15 : 14 ≤ periodLength l 15 := by cases l <;> decide
  have hr : roll calendario.opn (received.toDays + periodLength l 8) ≤ k :=
    firstFrom_le_of _ _ _ _ (by omega) ho
  have hs : received.toDays + periodLength l 15 ≤
      ultimoDia (received.toDays + periodLength l 15) := roll_ge _ _
  refine ⟨Nat.le_refl _, h.1, ?_⟩
  have := h.2
  omega

end Law.Acts.Lei_130_1999.P001
