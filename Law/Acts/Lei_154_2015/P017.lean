import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 154/2015 (Estatuto da Ordem dos Solicitadores e dos Agentes de Execução), arts. 75 to 175

## Articles formalized (Lei 154/2015 [anexo])
75 (replacement of the bastonário), 78 (loss of mandate), 84 (notice for late payment, suspension of services),
85 (document-security fee), 87 n.º 2 (budget proposals by 15 October), 94 n.º 1 b) (four-year correspondent members),
101 n.º 1 and 5 (archives), 103 (impediments), 105 (requirements of inscription), 106 (inidoneidade),
108 (start of functions, secondary offices), 115 (new inscription), 117 (seizure of cédula and seals),
125 f) (30 days to ask suspension), 131 n.º 2, 3 (public statements), 133 n.º 5, 6 (patrono),
137 n.º 3 (60 days), 147 (liquidation of the client account), 166 (agente de execução impediments),
167 (limits on designation), 169 n.º 2, 170 n.º 2 (continuing training), 171 (client accounts),
175 (caixa de compensações).

## Modelling choices and readings
* Periods "no prazo de N dias" are met when the elapsed number of days is at most `N`; a deadline is missed when it is
  strictly greater. Periods "há menos de N anos" / "superior a N" are strict as written; "mínimo de cinco anos" is
  non-strict. Where a period is a count of months, years are given as months (`12 ×`).
* Arts. 101 n.º 1 («suspensos por período superior a dois anos») and 147 n.º 1 b) («suspenso por
  período superior a seis meses») speak of one suspension: it is measured from the day it started
  to the day it ended, or to the current day, date to date. For a suspension imposed for a fixed
  term the other reading compares that term.
* Art. 105 n.º 4 b) and n.º 5 d): the application is made to the Order, in an administrative
  procedure, so the end of the five or three years passes from a Saturday, Sunday or holiday to the
  next working day (DL 4/2015 [anexo] art. 87 f)).
* The windows «nos últimos três anos» (art. 103 n.º 2 b)) and «nos últimos dois anos» (art. 166
  n.º 2 b)) are counted in whole months.
* Art. 115 n.º 2 "há menos de 10 anos" and n.º 3 "período ininterrupto superior a" run from the
  day of the cancellation, or of the start of the inactivity, to the day of the request, date to
  date (DL 47344/1966 [anexo] art. 279 c)).
* Majorities: "dois terços" / "três quartos" of the members (or of their votes) is read as at least that fraction,
  `3 * votes ≥ 2 * members`. Art. 75 n.º 1 counts "a totalidade dos seus membros" (all members), art. 78 n.º 3 and 4
  "dos votos dos respetivos membros" (also taken over all members).
* Art. 75 n.º 2: the 30 days are counted from the recognition; interim assumption happens once they have run out
  without a designation. Art. 78 n.º 1 b): "mais de três reuniões seguidas" means at least 4, "cinco reuniões
  interpoladas" means five (the "mais de" is read as governing only the consecutive limb).
* Art. 85: the 0,2 % rate is `200` milli-percent of the UC; fees are exact, in units of 10⁻⁵ cent (`Law.scaled`).
  The 0,5 % cap of n.º 7 is applied to the rate in force for paper and for dematerialised documents.
* Art. 108 n.º 4: the annual fee of one UC is read per secondary office.
* Art. 137 n.º 3: the 60 days are read as running from the occurrence of the fact.
* Art. 170 n.º 2 e): the two years run from the first failed exam (the text says "o exame referido na alínea anterior").
* Art. 171 n.º 5: the 1/20 UC threshold is read per beneficiary's share of the interest, strictly above.
* Art. 175 n.º 5: "Deduzido o montante destinado ao fundo de garantia, são cativadas 1/3 das receitas" is read as one
  third of the revenue remaining after the 15 %; the other reading (one third of all revenue) is also defined and
  compared. Amounts are cents, rounded down.
* Judgment facts (motivo fundamentado, "injustificada", crime desonroso, "conveniente") are `Bool` inputs;
  regulation-defined values (minimum credits) are parameters.

## Findings
* Art. 115 n.º 3 versus n.ºs 1 and 2 (`Art115.stage_conflict`): depends on the reading. N.º 1 (via
  art. 105 n.º 2) imposes the stage on those whose cancellation is at least 10 years old, and n.º 3
  has it «não sendo exigível» after an uninterrupted inactivity of more than five (solicitador) or
  three (agente de execução) years.
  - «não sendo exigível» is an exemption and the cancellation implies inactivity: every such person
    has been inactive for more than the threshold, so the stage requirement of n.º 1 has no
    application at all;
  - the cancellation does not by itself imply that the activity was not exercised, or the «não» is a
    slip and the stage is required after that inactivity, the likely intention: n.º 1 then keeps its
    content. No conflict.

## Left out
Art. 78 n.º 2, art. 84 n.º 1, 3, 4, art. 87 n.º 1, 3, art. 94 n.º 1 c), n.º 2, 3, art. 101 n.º 2 to 4, art. 103 n.º 1, 6,
art. 105 n.º 1, 6, 7, art. 106 n.º 4, 6, 8, 9, art. 108 n.º 2, 3, art. 115 n.º 4, art. 125 a) to e), g) to i),
art. 133 n.º 1 to 4, art. 137 n.º 1, 2, art. 147 n.º 3 to 6, art. 166 n.º 1, art. 167 n.º 2, 4, art. 169 n.º 1,
art. 170 n.º 1, 3, 4, art. 171 n.º 1, 3, 4, 6 to 9, 12, art. 175 n.º 1, 3, 7 to 9 (competences, content of regulations,
procedure without a decidable condition). Art. 106 n.º 4 (list of crimes) is reduced to a Bool input.
-/

namespace Law.Acts.Lei_154_2015.P017

open Law

/-- At least two thirds of `members` are in `votes`. -/
def twoThirds (votes members : Nat) : Prop := 3 * votes ≥ 2 * members

/-- At least three quarters of `members` are in `votes`. -/
def threeQuarters (votes members : Nat) : Prop := 4 * votes ≥ 3 * members

instance (v m : Nat) : Decidable (twoThirds v m) := inferInstanceAs (Decidable (3 * v ≥ 2 * m))
instance (v m : Nat) : Decidable (threeQuarters v m) := inferInstanceAs (Decidable (4 * v ≥ 3 * m))

/-! ## Art. 75 -/
namespace Art75

/-- Source: Lei 154/2015 [anexo] art. 75 n.º 1 (vigor 2024-04-01). The council designates a vice-president as new bastonário by at least 2/3 of all its members. -/
def validDesignation (isVicePresident : Bool) (votes members : Nat) : Prop :=
  isVicePresident = true ∧ twoThirds votes members

/-- Source: Lei 154/2015 [anexo] art. 75 n.º 2 (vigor 2024-04-01). The first vice-president takes over on an interim basis once 30 days have elapsed since recognition without a valid designation. -/
def interimTakesOver (daysSinceRecognition : Nat) (designationDay : Option Nat) (validMajority : Bool) : Prop :=
  daysSinceRecognition > 30 ∧ ¬ (validMajority = true ∧ ∃ d, designationDay = some d ∧ d ≤ 30)

/-- A designation reached within the 30 days prevents the interim. -/
theorem no_interim_if_designated (e d : Nat) (h : d ≤ 30) : ¬ interimTakesOver e (some d) true :=
  fun ⟨_, hn⟩ => hn ⟨rfl, d, rfl, h⟩

/-- A bare two-thirds of 7 members: 5 votes suffice, 4 do not. -/
example : twoThirds 5 7 ∧ ¬ twoThirds 4 7 := by decide

end Art75

/-! ## Art. 78 -/
namespace Art78

/-- Facts about a member of an organ. -/
structure Member where
  isAssociate : Bool
  inscriptionSuspendedOrCancelled : Bool
  unjustifiedConsecutiveAbsences : Nat
  unjustifiedInterpolatedAbsences : Nat
  earlyElectionsDecided : Bool

/-- Source: Lei 154/2015 [anexo] art. 78 n.º 1 (vigor 2024-04-01). Grounds for loss of mandate: suspended or cancelled inscription of an associate; more than three consecutive or five interpolated unjustified absences; decision to call early elections. -/
def losesMandate (m : Member) : Prop :=
  (m.isAssociate = true ∧ m.inscriptionSuspendedOrCancelled = true) ∨
  m.unjustifiedConsecutiveAbsences > 3 ∨ m.unjustifiedInterpolatedAbsences ≥ 5 ∨
  m.earlyElectionsDecided = true

/-- Source: Lei 154/2015 [anexo] art. 78 n.º 3 (vigor 2024-04-01). Loss for absences is recognised by the organ by at least 3/4 of the votes of its members. -/
def absenceLossRecognised (votes members : Nat) : Prop := threeQuarters votes members

/-- Source: Lei 154/2015 [anexo] art. 78 n.º 4 (vigor 2024-04-01). A delegado's loss for absences is recognised by the regional council by at least 3/4 of the votes of its members. -/
def delegateLossRecognised (votes councilMembers : Nat) : Prop := threeQuarters votes councilMembers

/-- Three consecutive absences alone do not cause the loss; four do. -/
theorem consecutive_threshold :
    ¬ losesMandate ⟨true, false, 3, 0, false⟩ ∧ losesMandate ⟨true, false, 4, 0, false⟩ := by
  constructor <;> simp [losesMandate]

/-- Four interpolated absences do not cause the loss; five do. -/
theorem interpolated_threshold :
    ¬ losesMandate ⟨true, false, 0, 4, false⟩ ∧ losesMandate ⟨true, false, 0, 5, false⟩ := by
  constructor <;> simp [losesMandate]

end Art78

/-! ## Art. 84 -/
namespace Art84

inductive Receipt | quota | taxa | multa | outraObrigatoria
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 84 n.º 2 (vigor 2024-04-01). After a missed due date a notice is issued giving 15 days to pay. -/
def noticeDeadline (notice : Date) : Date := notice.addDays 15

/-- Source: Lei 154/2015 [anexo] art. 84 n.º 5 (vigor 2024-04-01). Services may be suspended for unpaid taxas, multas or other mandatory revenue (not quotas), as the regulations provide. -/
def mayCeaseServices (r : Receipt) (unpaid regulationsProvide : Bool) : Prop :=
  unpaid = true ∧ regulationsProvide = true ∧ r ≠ Receipt.quota

theorem no_suspension_for_quota (u g : Bool) : ¬ mayCeaseServices .quota u g :=
  fun ⟨_, _, h⟩ => h rfl

example : noticeDeadline ⟨2024, 12, 20⟩ = ⟨2025, 1, 4⟩ := by decide

end Art84

/-! ## Art. 85 -/
namespace Art85

/-- Acts that trigger the document-security fee. -/
inductive ActKind
  | citacao | notificacaoAvulsa | certificacaoAutenticacao
  | requerimento (paper firstIntervention : Bool)

/-- Source: Lei 154/2015 [anexo] art. 85 n.º 3 (vigor 1900-01-01). Acts a) to c) always; d) only paper requests on the first intervention in a process. -/
def triggersFee : ActKind → Bool
  | .citacao => true
  | .notificacaoAvulsa => true
  | .certificacaoAutenticacao => true
  | .requerimento paper first => paper && first

/-- Base rate, milli-percent of the UC (0,2 %). -/
def baseRate : Rate := 200

/-- Cap of n.º 7, milli-percent of the UC (0,5 %). -/
def maxRate : Rate := 500

/-- Source: Lei 154/2015 [anexo] art. 85 n.º 6 (vigor 1900-01-01). The dematerialised value may be halved by the general assembly. -/
def dematRate (rate : Int) (halved : Bool) : Int := if halved then rate / 2 else rate

/-- Source: Lei 154/2015 [anexo] art. 85 n.º 7 (vigor 1900-01-01). The rates of n.º 3 and 6 may be raised by the assembly up to 0,5 % of the UC. -/
def rateAllowed (r : Rate) : Prop := 0 ≤ r ∧ r ≤ maxRate

/-- Source: Lei 154/2015 [anexo] art. 85 n.º 3 (vigor 1900-01-01). Amount owed for one act: rate of the UC when the act triggers it, else zero (units of 10⁻⁵ cent). -/
def fee (uc : Cents) (rate : Rate) (a : ActKind) : Int :=
  if triggersFee a then scaled uc rate else 0

/-- A halved dematerialised rate never exceeds the paper rate, and stays within the cap. -/
theorem halved_within_cap (r : Int) (h : 0 ≤ r) (hc : r ≤ 500) :
    rateAllowed (dematRate r true) ∧ dematRate r true ≤ r := by
  have : dematRate r true = r / 2 := by simp [dematRate]
  rw [this]
  have e : maxRate = 500 := rfl
  unfold rateAllowed
  rw [e]
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · show (0 : Int) ≤ r / 2
    omega
  · show r / 2 ≤ (500 : Int)
    omega
  · show r / 2 ≤ r
    omega

/-- The default fee on a citation with a UC of EUR 102 is 20,4 cents-times-10⁵ units: 102 EUR × 0,2 % = 20,4 cents. -/
example : fee 10200 baseRate .citacao = 2040000 := by decide

end Art85

/-! ## Art. 87 -/
namespace Art87

/-- Source: Lei 154/2015 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Regional councils and colleges send their budget proposals to the general council by 15 October. -/
def proposalOnTime (sent : Date) : Prop := sent.m < 10 ∨ (sent.m = 10 ∧ sent.d ≤ 15)

instance (s : Date) : Decidable (proposalOnTime s) := inferInstanceAs (Decidable (_ ∨ _))

example : proposalOnTime ⟨2025, 10, 15⟩ ∧ ¬ proposalOnTime ⟨2025, 10, 16⟩ := by decide

end Art87

/-! ## Art. 94 -/
namespace Art94

/-- Source: Lei 154/2015 [anexo] art. 94 n.º 1 a), b) (vigor 2024-04-01). Correspondent member: a registered professional who asked to suspend activity and declared to remain as correspondent; or a natural person the general council deems convenient, for four years (48 months). -/
def isCorrespondent (regular requestedSuspension declaredKeep : Bool)
    (naturalPerson councilConsiders : Bool) (monthsSinceGranted : Nat) : Prop :=
  (regular = true ∧ requestedSuspension = true ∧ declaredKeep = true) ∨
  (naturalPerson = true ∧ councilConsiders = true ∧ monthsSinceGranted < 48)

end Art94

/-! ## Art. 101 -/
namespace Art101

/-- Facts about the holder of documents. -/
structure Holder where
  transmitted : Bool
  deceased : Bool
  incapable : Bool
  askedCessation : Bool
  definitivelyBarred : Bool
  /-- the first day of the suspension; `none`: not suspended -/
  suspendedSince : Option Date
  /-- the day it is measured: the day the suspension ended, or the current day -/
  today : Date

/-- Source: Lei 154/2015 [anexo] art. 101 n.º 1 (vigor 2024-04-01). The Order must keep the
documents not transmitted if the holder died, became incapable, asked to cease, was definitively
barred or was suspended for more than two years. -/
def mustKeepArchive (h : Holder) : Prop :=
  h.transmitted = false ∧
  (h.deceased = true ∨ h.incapable = true ∨ h.askedCessation = true ∨
   h.definitivelyBarred = true ∨
   h.suspendedSince.any (fun d => decide (Law.Prazos.addMonths d 24 < h.today)) = true)

/-- Source: Lei 154/2015 [anexo] art. 101 n.º 5 (vigor 2024-04-01). After the mandatory periods the Order must see to destruction of documents whose archiving is useless. -/
def mustDestroy (periodsExpired uselessToKeep : Bool) : Prop :=
  periodsExpired = true ∧ uselessToKeep = true

/-- Suspended since 10 January 2025: exactly two years, on 10 January 2027, are not enough; two
years and twenty days are. -/
example : ¬ mustKeepArchive ⟨false, false, false, false, false, some ⟨2025, 1, 10⟩,
      ⟨2027, 1, 10⟩⟩ ∧
    mustKeepArchive ⟨false, false, false, false, false, some ⟨2025, 1, 10⟩, ⟨2027, 1, 30⟩⟩ := by
  unfold mustKeepArchive
  decide

end Art101

/-! ## Art. 103 -/
namespace Art103

/-- Source: Lei 154/2015 [anexo] art. 103 n.º 2 b) (vigor 2024-04-01). Impeded from working for an entity to which the associate provides or provided, in the last three years (36 months), the listed services. -/
def impededB (providesNow : Bool) (monthsSinceEnd : Option Nat) : Prop :=
  providesNow = true ∨ ∃ m, monthsSinceEnd = some m ∧ m ≤ 36

/-- Source: Lei 154/2015 [anexo] art. 103 n.º 2 c) (vigor 2024-04-01). Impeded from acts or influence at entities where the associate holds or held functions that may concretely raise an incompatibility, if they conflict with the deontological rules. -/
def impededC (heldFunctions couldRaiseIncompatibility conflictsDeontology : Bool) : Prop :=
  heldFunctions = true ∧ couldRaiseIncompatibility = true ∧ conflictsDeontology = true

/-- Source: Lei 154/2015 [anexo] art. 103 n.º 3 (vigor 2024-04-01). Municipal assembly members and staff may not sue their own municipality, nor take part in assembly matters where they have a professional interest. -/
def municipalImpeded (inAssemblyOrOffice suingOwnMunicipality assemblyMatterWithInterest : Bool) : Prop :=
  inAssemblyOrOffice = true ∧ (suingOwnMunicipality = true ∨ assemblyMatterWithInterest = true)

/-- Source: Lei 154/2015 [anexo] art. 103 n.º 4 (vigor 2024-04-01). Associates of art. 102 n.º 2 a) may not bring money actions against the State. -/
def impededVsState (inArt102n2a pecuniaryActionAgainstState : Bool) : Prop :=
  inArt102n2a = true ∧ pecuniaryActionAgainstState = true

/-- Source: Lei 154/2015 [anexo] art. 103 n.º 5 (vigor 2024-04-01). Councillors without allotted time may not sue their municipality nor take part in executive matters where they have a professional interest. -/
def vereadorImpeded (vereadorWithoutTime suingOwnMunicipality executiveMatterWithInterest : Bool) : Prop :=
  vereadorWithoutTime = true ∧ (suingOwnMunicipality = true ∨ executiveMatterWithInterest = true)

/-- Exactly three years (36 months) after the end of the services the impediment still applies; 37 months it does not. -/
example : impededB false (some 36) ∧ ¬ impededB false (some 37) := by
  constructor
  · exact Or.inr ⟨36, rfl, by decide⟩
  · rintro (h | ⟨m, hm, hle⟩)
    · cases h
    · cases hm; omega

end Art103

/-! ## Art. 105 -/
namespace Art105

/-- Facts on an applicant for inscription. -/
structure Applicant where
  stageConcluded : Bool
  degreeSolicitadoriaOrLaw : Bool
  foreignDegreeRecognised : Bool
  noIncompatibility : Bool
  notInterdictedNorInhabilitated : Bool
  notInidoneo : Bool

/-- Source: Lei 154/2015 [anexo] art. 105 n.º 2, 3 (vigor 2024-04-01). General requirements: stage concluded; Portuguese or recognised foreign degree; no incompatibility; not interdicted/inhabilitated; not inidóneo. -/
def generalRequirements (a : Applicant) : Prop :=
  a.stageConcluded = true ∧ (a.degreeSolicitadoriaOrLaw = true ∨ a.foreignDegreeRecognised = true) ∧
  a.noIncompatibility = true ∧ a.notInterdictedNorInhabilitated = true ∧ a.notInidoneo = true

/-- The end of a period of an administrative procedure, passed from a Saturday, Sunday or holiday
to the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Date) : Date :=
  Date.ofDays (Law.Prazos.roll Law.Prazos.calendario.opn fim.toDays)

/-- Source: Lei 154/2015 [anexo] art. 105 n.º 4 (vigor 2024-04-01). Solicitors with Portuguese
qualifications also need a favourable stage report and to apply by the end of the five years after
completing the stage. -/
def solicitorExtra (favourableReport : Bool) (stageEnd applied : Date) : Prop :=
  favourableReport = true ∧ applied ≤ passaFimAdm (Law.Prazos.addMonths stageEnd 60)

/-- Facts for an agente de execução applicant. -/
structure AEFacts where
  portugueseNationality : Bool
  inDebtorListLast10Years : Bool
  stagePassed : Bool
  /-- the day the stage was completed with success -/
  stageEnd : Date
  /-- the day the inscription was requested -/
  applied : Date
  /-- Was an agente de execução more than three years ago. -/
  wasAEOverThreeYearsAgo : Bool
  passedExam : Bool
  caajFavourable : Bool

/-- Source: Lei 154/2015 [anexo] art. 105 n.º 5 (vigor 2024-04-01). Additional requirements for the agentes de execução college: nationality, no public-debtor listing in 10 years, stage passed, apply within three years (36 months), and exam plus CAAJ opinion if a former agent of over three years ago. -/
def aeRequirements (f : AEFacts) : Prop :=
  f.portugueseNationality = true ∧ f.inDebtorListLast10Years = false ∧ f.stagePassed = true ∧
  f.applied ≤ passaFimAdm (Law.Prazos.addMonths f.stageEnd 36) ∧
  (f.wasAEOverThreeYearsAgo = true → f.passedExam = true ∧ f.caajFavourable = true)

/-- Source: Lei 154/2015 [anexo] art. 105 n.º 2 to 5 (vigor 2024-04-01). A solicitor with Portuguese qualifications may enrol iff the general requirements and the n.º 4 extras hold. -/
def solicitorMayEnrol (a : Applicant) (favourableReport : Bool) (stageEnd applied : Date) : Prop :=
  generalRequirements a ∧ solicitorExtra favourableReport stageEnd applied

/-- Stage completed on 10 January 2021: the five years end on Saturday, 10 January 2026, so the
application is in time up to Monday the 12th, and no longer twenty days after the five years. -/
example : solicitorExtra true ⟨2021, 1, 10⟩ ⟨2026, 1, 12⟩ ∧
    ¬ solicitorExtra true ⟨2021, 1, 10⟩ ⟨2026, 1, 13⟩ ∧
    ¬ solicitorExtra true ⟨2021, 1, 10⟩ ⟨2026, 1, 30⟩ := by
  unfold solicitorExtra
  decide +kernel

end Art105

/-! ## Art. 106 -/
namespace Art106

/-- Facts for the inidoneidade test. -/
structure Record where
  convictedDishonouringCrime : Bool
  /-- Months since a final insolvency declaration, if any. -/
  monthsSinceInsolvency : Option Nat
  disciplinaryAboveFine : Bool
  rehabilitated : Bool
  /-- The competent organ justifiably finds the conditions of idoneidade met. -/
  organFindsIdoneous : Bool

/-- Source: Lei 154/2015 [anexo] art. 106 n.º 3 (vigor 2024-04-01). Situations that make a person inidóneo: conviction for a dishonouring crime; insolvency declared less than 10 years (120 months) ago; disciplinary penalty above a fine. -/
def listedSituation (r : Record) : Prop :=
  r.convictedDishonouringCrime = true ∨ (∃ m, r.monthsSinceInsolvency = some m ∧ m < 120) ∨
  r.disciplinaryAboveFine = true

/-- Source: Lei 154/2015 [anexo] art. 106 n.º 3, 5 (vigor 2024-04-01). Inidóneo: a listed situation, unless rehabilitated or the organ justifiably finds otherwise. -/
def inidoneo (r : Record) : Prop :=
  listedSituation r ∧ r.rehabilitated = false ∧ r.organFindsIdoneous = false

/-- Source: Lei 154/2015 [anexo] art. 106 n.º 7 (vigor 2024-04-01). Refusal or cancellation for inidoneidade needs 2/3 of the votes of the members of the organ. -/
def refusalForInidoneidadeValid (votes members : Nat) : Prop := twoThirds votes members

/-- Source: Lei 154/2015 [anexo] art. 106 n.º 1, 2 (vigor 2024-04-01). Inscription is refused when the requirements are unmet (other than idoneidade) and may be refused or cancelled for inidoneidade. -/
def mayRefuseOrCancel (requirementsMetExceptIdoneity : Bool) (r : Record) (votes members : Nat) : Prop :=
  requirementsMetExceptIdoneity = false ∨ (inidoneo r ∧ refusalForInidoneidadeValid votes members)

/-- Insolvency exactly 10 years ago is outside the listed situation. -/
example : ¬ listedSituation ⟨false, some 120, false, false, false⟩ := by
  rintro (h | ⟨m, hm, hl⟩ | h)
  · cases h
  · cases hm; omega
  · cases h

/-- A rehabilitated person with a listed situation is not inidóneo. -/
theorem rehabilitated_not_inidoneo (r : Record) (h : r.rehabilitated = true) : ¬ inidoneo r :=
  fun ⟨_, hr, _⟩ => by rw [h] at hr; cases hr

end Art106

/-! ## Art. 108 -/
namespace Art108

/-- Source: Lei 154/2015 [anexo] art. 108 n.º 1 (vigor 2024-04-01). An agente de execução may start functions only with the minimum IT structures and after the oath. -/
def mayStartFunctions (hasMinimumIT oathTaken : Bool) : Prop :=
  hasMinimumIT = true ∧ oathTaken = true

/-- Source: Lei 154/2015 [anexo] art. 108 n.º 4 (vigor 2024-04-01). Annual fee of one UC (read per secondary office), revenue of the CAAJ. -/
def annualSecondaryOfficeFee (uc : Cents) (secondaryOffices : Nat) : Cents := uc * secondaryOffices

end Art108

/-! ## Art. 115 -/
namespace Art115

inductive Profession | solicitador | agenteExecucao
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 115 n.º 1, 2 (vigor 2024-04-01). A new inscription must meet the requirements of art. 105 n.º 2 to 5 at the date of the request, unless the cancellation is less than 10 years (120 months) old. -/
def mustMeetCurrentRequirements (cancelled today : Date) : Prop :=
  ¬ today < Law.Prazos.addMonths cancelled 120

/-- Source: Lei 154/2015 [anexo] art. 115 n.º 3 (vigor 2024-04-01). Inactivity threshold in years: solicitador five, agente de execução three. -/
def inactivityYears : Profession → Nat
  | .solicitador => 5
  | .agenteExecucao => 3

/-- Source: Lei 154/2015 [anexo] art. 115 n.º 3 (vigor 2024-04-01). Literal reading: the stage is not required when the uninterrupted inactivity before the request exceeds the threshold. -/
def stageNotRequired (p : Profession) (inactiveSince today : Date) : Prop :=
  Law.Prazos.addMonths inactiveSince (12 * inactivityYears p) < today

/-- A solicitador inactive since 10 January 2021: no stage from 11 January 2026 on. -/
example : ¬ stageNotRequired .solicitador ⟨2021, 1, 10⟩ ⟨2026, 1, 10⟩ ∧
    stageNotRequired .solicitador ⟨2021, 1, 10⟩ ⟨2026, 1, 11⟩ := by
  unfold stageNotRequired
  decide

/-- Fewer years from an earlier day of a valid date end before ten years from a later one. -/
theorem ends_before_ten_years {i c : Date} (vi : i.valid = true) (vc : c.valid = true) (h : i ≤ c)
    {k : Nat} (hk : k < 10) :
    Law.Prazos.addMonths i (12 * k) < Law.Prazos.addMonths c 120 := by
  have dim : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m
    unfold Date.daysInMonth
    (repeat' split) <;> omega
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at vi vc
  have hi := dim i.y i.m
  have hc := dim c.y c.m
  have h' : i.y * 10000 + i.m * 100 + i.d ≤ c.y * 10000 + c.m * 100 + c.d := h
  have hy : i.y ≤ c.y := by omega
  show Date.key _ < Date.key _
  simp only [Law.Prazos.addMonths, Date.key]
  have h1 := dim (i.y + (i.m - 1 + 12 * k) / 12) ((i.m - 1 + 12 * k) % 12 + 1)
  have h2 := Nat.le_trans (Nat.min_le_right i.d _) h1
  generalize min i.d (Date.daysInMonth _ _) = x at h2 ⊢
  generalize min c.d (Date.daysInMonth _ _) = z
  omega

/-- Source: Lei 154/2015 [anexo] art. 115 n.º 3 (vigor 2024-04-01). The reinscription exam is always required. -/
def examRequired (_p : Profession) : Prop := True

/-- Finding that depends on the reading: whoever is subject to n.º 1 (cancellation at least 10 years
old) and has been inactive since then (`hi`) is over the thresholds of n.º 3, hence exempt, if «não
sendo exigível» is an exemption, from the stage that n.º 1 (through art. 105 n.º 2) demands. No
conflict if the «não» is a slip, or if the cancellation does not imply inactivity. -/
theorem stage_conflict (p : Profession) (cancelled inactive today : Date)
    (vc : cancelled.valid = true) (vi : inactive.valid = true)
    (hc : mustMeetCurrentRequirements cancelled today) (hi : inactive ≤ cancelled) :
    stageNotRequired p inactive today := by
  have served : Law.Prazos.addMonths cancelled 120 ≤ today := Nat.le_of_not_lt hc
  have hk : inactivityYears p < 10 := by cases p <;> decide
  exact Nat.lt_of_lt_of_le (ends_before_ten_years vi vc hi hk) served

end Art115

/-! ## Art. 117 -/
namespace Art117

/-- Source: Lei 154/2015 [anexo] art. 117 (vigor 1900-01-01). The suspended or struck-off associate must hand over cédula and seals within 15 days of notification. -/
def handoverDeadline (notified : Date) : Date := notified.addDays 15

/-- Source: Lei 154/2015 [anexo] art. 117 (vigor 1900-01-01). Publicity of the non-delivery is allowed once the 15 days have elapsed without delivery. -/
def mayPublicise (suspendedOrCancelled delivered : Bool) (daysSinceNotice : Nat) : Prop :=
  suspendedOrCancelled = true ∧ delivered = false ∧ daysSinceNotice > 15

end Art117

/-! ## Art. 125 -/
namespace Art125

/-- Source: Lei 154/2015 [anexo] art. 125 f) (vigor 1900-01-01). Duty to request suspension within 30 days of a supervening incompatibility. -/
def suspensionRequestOnTime (daysSinceIncompatibility : Nat) : Prop := daysSinceIncompatibility ≤ 30

end Art125

/-! ## Art. 131 -/
namespace Art131

/-- Source: Lei 154/2015 [anexo] art. 131 n.º 2 (vigor 1900-01-01). The authorisation request is tacitly granted if not decided within three working days. -/
def tacitlyGranted (decided : Bool) (workingDaysElapsed : Nat) : Prop :=
  decided = false ∧ workingDaysElapsed > 3

/-- Source: Lei 154/2015 [anexo] art. 131 n.º 3 (vigor 1900-01-01). In manifest urgency, the bastonário must be informed of the reasons within five working days. -/
def urgencyReportOnTime (workingDays : Nat) : Prop := workingDays ≤ 5

end Art131

/-! ## Art. 133 -/
namespace Art133

/-- Source: Lei 154/2015 [anexo] art. 133 n.º 5 (vigor 2024-04-01). A patrono needs at least five years (60 months) of valid inscription and no sanction above a fine. -/
def mayBePatrono (isSolicitorOrAE : Bool) (validInscriptionMonths : Nat) (sanctionAboveFine : Bool) : Prop :=
  isSolicitorOrAE = true ∧ validInscriptionMonths ≥ 60 ∧ sanctionAboveFine = false

/-- Source: Lei 154/2015 [anexo] art. 133 n.º 6 (vigor 2024-04-01). A reasoned written refusal must be filed within 10 days of notice of the appointment. -/
def refusalOnTime (reasoned written : Bool) (daysSinceNotice : Nat) : Prop :=
  reasoned = true ∧ written = true ∧ daysSinceNotice ≤ 10

end Art133

/-! ## Art. 137 -/
namespace Art137

/-- Source: Lei 154/2015 [anexo] art. 137 n.º 3 (vigor 1900-01-01). If the fact arises after the recognition request, the associative organisation must be identified within 60 days (counted from the fact). -/
def identificationOnTime (daysSinceFact : Nat) : Prop := daysSinceFact ≤ 60

end Art137

/-! ## Art. 147 -/
namespace Art147

/-- Facts about a solicitor's client account. -/
structure Case where
  deceasedOrIncapable : Bool
  /-- the first day of the suspension; `none`: not suspended -/
  suspendedSince : Option Date
  /-- the day it is measured: the day the suspension ended, or the current day -/
  today : Date
  barredDefinitivelyOrCancelledDisciplinary : Bool
  askedSuspensionOrCancellation : Bool

/-- Source: Lei 154/2015 [anexo] art. 147 n.º 1 (vigor 2024-04-01). The account is liquidated on
death, incapacity or interdiction; suspension over six months, definitive interdiction or
disciplinary cancellation; or a request for suspension or cancellation. -/
def liquidate (c : Case) : Prop :=
  c.deceasedOrIncapable = true ∨
  c.suspendedSince.any (fun d => decide (Law.Prazos.addMonths d 6 < c.today)) = true ∨
  c.barredDefinitivelyOrCancelledDisciplinary = true ∨ c.askedSuspensionOrCancellation = true

/-- Source: Lei 154/2015 [anexo] art. 147 n.º 7 (vigor 2024-04-01). Shortfall: each creditor receives a share proportional to the claim (rounded down). -/
def rateio (available totalClaims claim : Nat) : Nat := claim * available / totalClaims

/-- Source: Lei 154/2015 [anexo] art. 147 n.º 8 (vigor 2024-04-01). The cost of liquidation is borne by the associate who caused it. -/
def costBearer (causedByAssociate : Bool) : Prop := causedByAssociate = true

/-- With a shortfall, no creditor receives more than the claim. -/
theorem rateio_le_claim (available totalClaims claim : Nat) (h : available ≤ totalClaims) :
    rateio available totalClaims claim ≤ claim := by
  unfold rateio
  apply Nat.div_le_of_le_mul
  rw [Nat.mul_comm totalClaims claim]
  exact Nat.mul_le_mul_left claim h

/-- Suspended since 10 January 2026: exactly six months, on 10 July, are not enough; six months
and twenty days are. -/
example : ¬ liquidate ⟨false, some ⟨2026, 1, 10⟩, ⟨2026, 7, 10⟩, false, false⟩ ∧
    liquidate ⟨false, some ⟨2026, 1, 10⟩, ⟨2026, 7, 30⟩, false, false⟩ := by
  unfold liquidate
  decide

end Art147

/-! ## Art. 166 -/
namespace Art166

/-- Source: Lei 154/2015 [anexo] art. 166 n.º 2 (vigor 1900-01-01). Specific impediments: having taken part in obtaining the enforced title (unless as own act of an agent), or having represented a party in the last two years (24 months). -/
def ownImpediment (participatedInTitle titleWasOwnAct : Bool) (monthsSinceRepresenting : Option Nat) : Prop :=
  (participatedInTitle = true ∧ titleWasOwnAct = false) ∨ ∃ m, monthsSinceRepresenting = some m ∧ m ≤ 24

/-- Source: Lei 154/2015 [anexo] art. 166 n.º 3, 4 (vigor 1900-01-01). Impediments extend to partners and those sharing the structure or premises. -/
def impeded (own partnerOrSharer sharedPremises : Prop) : Prop := own ∨ partnerOrSharer ∨ sharedPremises

/-- Source: Lei 154/2015 [anexo] art. 166 n.º 5 (vigor 1900-01-01). Representing a party in an execution where one acted as agente de execução requires having ceased at least three years (36 months) earlier. -/
def mayRepresentParty (ceasedMonthsAgo : Nat) : Prop := ceasedMonthsAgo ≥ 36

end Art166

/-! ## Art. 167 -/
namespace Art167

/-- Source: Lei 154/2015 [anexo] art. 167 n.º 1 (vigor 1900-01-01). The CAAJ may set the maximum number of processes only up to 15 June of each year. -/
def limitSetOnTime (d : Date) : Prop := d.m < 6 ∨ (d.m = 6 ∧ d.d ≤ 15)

instance (d : Date) : Decidable (limitSetOnTime d) := inferInstanceAs (Decidable (_ ∨ _))

/-- Source: Lei 154/2015 [anexo] art. 167 n.º 3 (vigor 1900-01-01). The professional council must decide the electronic request within 30 days, otherwise it is tacitly granted. -/
def tacitlyGranted (decided : Bool) (daysElapsed : Nat) : Prop := decided = false ∧ daysElapsed > 30

end Art167

/-! ## Art. 169 -/
namespace Art169

/-- Source: Lei 154/2015 [anexo] art. 169 n.º 2 (vigor 2024-04-01). Unjustified failure for over 30 days may lead to suspension of designation until the CAAJ attests compliance. -/
def maySuspendDesignation (unjustified : Bool) (daysLate : Nat) (caajAttestsCompliance : Bool) : Prop :=
  unjustified = true ∧ daysLate > 30 ∧ caajAttestsCompliance = false

end Art169

/-! ## Art. 170 -/
namespace Art170

/-- Source: Lei 154/2015 [anexo] art. 170 n.º 2 b), c) (vigor 1900-01-01). An agent with fewer credits than the regulation's minimum in two years must take the eliminatory exam. -/
def examRequired (credits minCredits : Nat) : Prop := credits < minCredits

/-- Source: Lei 154/2015 [anexo] art. 170 n.º 2 d) (vigor 1900-01-01). A new exam may be taken once six months have elapsed since the previous one. -/
def newExamAllowed (monthsSinceExam : Nat) : Prop := monthsSinceExam ≥ 6

/-- Source: Lei 154/2015 [anexo] art. 170 n.º 2 e) (vigor 1900-01-01). The CAAJ may order cancellation after two years (24 months) without passing the exam. -/
def cancellationDetermined (monthsSinceFirstExam : Nat) (passed : Bool) : Prop :=
  passed = false ∧ monthsSinceFirstExam ≥ 24

end Art170

/-! ## Art. 171 -/
namespace Art171

inductive Account | exequentes | executados
  deriving DecidableEq

inductive Amount | taxasDespesasHonorarios | quantiaExequendaEEncargos
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 171 n.º 2 (vigor 1900-01-01). Fees, expenses and honorários go to the exequentes account; sums for the claim and process costs to the executados account. -/
def requiredAccount : Amount → Account
  | .taxasDespesasHonorarios => .exequentes
  | .quantiaExequendaEEncargos => .executados

/-- Source: Lei 154/2015 [anexo] art. 171 n.º 5 (vigor 1900-01-01). A beneficiary's share of interest is paid if strictly above 1/20 UC; otherwise it is accumulated for the guarantee fund. -/
def interestPaidOut (uc share : Cents) : Prop := 20 * share > uc

instance (uc s : Cents) : Decidable (interestPaidOut uc s) := inferInstanceAs (Decidable (20 * s > uc))

/-- Source: Lei 154/2015 [anexo] art. 171 n.º 10 (vigor 1900-01-01). Destination of the credit balance on liquidation. -/
inductive Destination | ampliarFundoGarantia | agenteOuHerdeiros | none
  deriving DecidableEq

def balanceDestination (a : Account) (executadosAccountHasNoDebts : Bool) : Destination :=
  match a with
  | .executados => .ampliarFundoGarantia
  | .exequentes => if executadosAccountHasNoDebts then .agenteOuHerdeiros else .none

/-- Source: Lei 154/2015 [anexo] art. 171 n.º 11 (vigor 1900-01-01). Accounts created on or before 1 May 2012 must be reconciled. -/
def mustReconcile (created : Date) : Prop := created ≤ ⟨2012, 5, 1⟩

instance (d : Date) : Decidable (mustReconcile d) := inferInstanceAs (Decidable (d ≤ _))

/-- The n.º 10 b) case leaves the exequentes balance with no stated destination when the executados account has debts. -/
example : balanceDestination .exequentes false = .none := rfl

example : mustReconcile ⟨2012, 5, 1⟩ ∧ ¬ mustReconcile ⟨2012, 5, 2⟩ := by decide

end Art171

/-! ## Art. 175 -/
namespace Art175

/-- Source: Lei 154/2015 [anexo] art. 175 n.º 4 (vigor 1900-01-01). 15 % of annual revenue of the caixa goes to the guarantee fund (cents, rounded down). -/
def guaranteeFund (revenue : Nat) : Nat := revenue * 15 / 100

/-- Source: Lei 154/2015 [anexo] art. 175 n.º 5 (vigor 1900-01-01). One third of the revenue left after the fund deduction goes to the CAAJ (main reading). -/
def caaj (revenue : Nat) : Nat := (revenue - guaranteeFund revenue) / 3

/-- Alternative reading of n.º 5: one third of the whole revenue. -/
def caajAlt (revenue : Nat) : Nat := revenue / 3

/-- Source: Lei 154/2015 [anexo] art. 175 n.º 6 (vigor 1900-01-01). The transfer to the CAAJ is due by the end of the month after collection. -/
def transferDeadline (collected : Date) : Date :=
  if collected.m = 12 then ⟨collected.y + 1, 1, 31⟩
  else ⟨collected.y, collected.m + 1, Date.daysInMonth collected.y (collected.m + 1)⟩

/-- Source: Lei 154/2015 [anexo] art. 175 n.º 10 to 12 (vigor 1900-01-01). Unavailability of services for non-payment applies only if no direct debit was made, after written hearing and with at least 10 days' notice. -/
def mayCutServices (directDebitDone paymentOverdue hearingGiven : Bool) (noticeDays : Nat) : Prop :=
  directDebitDone = false ∧ paymentOverdue = true ∧ hearingGiven = true ∧ noticeDays ≥ 10

/-- Hearing period for the written reply, in days (n.º 11). -/
def hearingDays : Nat := 10

/-- The alternative reading always yields at least as much for the CAAJ. -/
theorem caaj_le_alt (r : Nat) : caaj r ≤ caajAlt r := by
  unfold caaj caajAlt guaranteeFund
  exact Nat.div_le_div_right (Nat.sub_le _ _)

/-- The two readings differ on EUR 1 000 (100 000 cents): 28 333 versus 33 333 cents. -/
example : caaj 100000 = 28333 ∧ caajAlt 100000 = 33333 := by decide

example : transferDeadline ⟨2024, 1, 20⟩ = ⟨2024, 2, 29⟩ := by decide

end Art175

end Law.Acts.Lei_154_2015.P017
