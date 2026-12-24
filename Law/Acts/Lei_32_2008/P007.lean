import Law.Common
import Law.Penal.Frames

/-!
# Lei 32/2008 (retention of electronic-communications data for criminal investigation),
# arts. 6, 9, 12, 13, 14, 16, 17, 18

## Articles formalized (text from `data/dre.sqlite3`)
* art. 6 (vigor 2024-02-06): one-year retention of civil-identification data, other base data and
  source IP addresses, counted from the conclusion of the communication (n.º 1); traffic and
  location data only under judicial authorization, contractual terms or special legal provision
  (n.º 2); 72-hour decision on the authorization request (n.º 3); no deletion while the request is
  pending (n.º 4); retention ceases once unnecessary (n.º 5); provider access only in legal or
  contractual cases (n.º 6).
* art. 9 (vigor 2024-02-06): conditions for authorizing transmission (n.ºs 1–4), CPP 252.º-A
  safeguard (n.º 5), notification of the data subject within 10 days and its deferral (n.ºs 7–8),
  transmission to other States (n.º 9).
* art. 12 (vigor 1900-01-01): contra-ordenações a)–d) and coima frames 1 500–50 000 € (natural
  persons) / 5 000–10 000 000 € (legal persons); attempt and negligence punishable.
* art. 13 (vigor 1900-01-01): crimes a)–c), prison up to 2 years or fine up to 240 days, doubled
  limits under n.º 2; attempt and negligence punishable.
* art. 14 (vigor 1900-01-01): CNPD competence (n.º 1) and 60 % State / 40 % CNPD split (n.º 2).
* art. 16 (vigor 2024-02-06): statistics for the previous civil year due to the CNPD by 1 March;
  no personal data.
* art. 17 (vigor 2024-02-06): biennial evaluation report due by 30 June of the following year.
* art. 18 (vigor 1900-01-01): effects 90 days after publication of the art. 7 n.º 3 portaria.

## Modelling choices and readings
* Dates: `Law.Date`. "um ano a contar da data da conclusão da comunicação" is the same calendar day of
  the following year (`addYear`; a 29 February start gives a 29 February of a non-leap year, which is
  ordered correctly by `Date.key`). Day periods are consecutive days (`Date.addDays`); the 72-hour
  period is counted in hours.
* Judgment facts (indispensability, proportionality, "fundadas razões", risk to the investigation,
  "estritamente necessário", equivalent protection level) are `Bool` inputs.
* Art. 9 n.º 5 refers to CPP art. 252.º-A without restating it; it is an opaque `Bool`
  (`cpp252AEmergency`) whose content is not modelled here.
* Art. 12 b) "incumprimento do prazo de conservação previsto no artigo 6.º" is read as deleting
  before the end of the period; keeping beyond it falls under the destruction duty of art. 7 n.º 1
  e), which art. 13 n.º 1 a) already reaches as a crime (not modelled here).
* Art. 13: Penal.Frames convention (1 year = 360 days); the n.º 2 aggravation doubles both limits.
* Art. 14 n.º 2: shares in milli-percent (`scaled`), exact.

## Findings
* Art. 14 n.º 1 (wrong reference): it gives the CNPD «a instrução dos processos de
  contra-ordenação e a respectiva aplicação de coimas relativas às condutas previstas no artigo
  anterior». The article before is art. 13, whose conducts «Constituem crime»; the
  contra-ordenações are in art. 12, which n.º 1 should cite. Only the reference is claimed, not
  that the contra-ordenações of art. 12 have no competent authority: art. 14 n.º 1 itself speaks
  of «processos de contra-ordenação» and of «coimas», which in this law exist only in art. 12.
  `art14_literal_empty` and `art14_literal_misses_art12` only show what the reference, taken to
  the letter, would give.

## Notes (not findings)
* Art. 12 n.º 1 a) punishes "a não conservação das categorias dos dados previstas no artigo 4.º",
  while after the 2024 amendment art. 6 n.º 2 makes retention of traffic and location data depend
  on judicial authorization. Art. 4 n.º 1 obliges retention only "nos termos previstos na presente
  lei", so the duty (and the offence) arises only once authorized: `art12a_no_breach_without_auth`.
* `art6_base_vs_traffic`: base data must be kept without any authorization; traffic data never
  without one of the three n.º 2 titles.
* `coima_legal_max_ratio`: the legal-person maximum is 200 times the natural-person maximum;
  `coima_frames_overlap`: the two frames overlap on 5 000–50 000 €.
* `aggravated_fine_exceeds_cp_rule`: the doubled art. 13 fine (480 days) exceeds the CP art. 47
  n.º 1 general maximum of 360 days (allowed: that maximum is "em regra").
* `notif_deferred_bound`: a deferred notification is never later than 10 days after closure of the
  inquérito, whatever happens to the reason for deferral.
* Art. 9 n.º 1 cites "categorias previstas no artigo 4.º" and n.ºs 7 and 9 "n.º 1 do artigo 4.º";
  both designate the same list (art. 4 n.ºs 2–7 only detail n.º 1).

## Left out
* Art. 6 n.º 7 (composition of the STJ formation that authorizes), art. 9 n.º 6 (quarterly
  extraction logs to the CNPD, no day fixed), art. 16 n.º 1 (CNPD's annual transmission to the
  Commission, no date), art. 17 n.º 1 (content of the report): organisational. The publication date
  of the art. 7 n.º 3 portaria is not in the text; it is a parameter of art. 18.
-/

namespace Law.Acts.Lei_32_2008.P007
open Law

/-- Same calendar day of the following year. -/
def addYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-! ## Art. 6 — retention period and rules -/

/-- Categories of data relevant to art. 6. -/
inductive DataKind
  | civilId          -- n.º 1 a)
  | otherBaseData    -- n.º 1 b)
  | sourceIP         -- n.º 1 c)
  | trafficLocation  -- n.º 2
  deriving DecidableEq, Repr

/-- Base data (art. 6 n.º 1 a)–c)). -/
def DataKind.isBase : DataKind → Bool
  | .trafficLocation => false
  | _ => true

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 1 (vigor 2024-02-06). End of the one-year retention of base
data, counted from the conclusion of the communication. -/
def baseRetentionEnd (conclusion : Date) : Date := addYear conclusion

/-- Source: Lei 32/2008 [corpo] art. 6 n.ºs 1–2 (vigor 2024-02-06). Whether the providers of art. 4
n.º 1 are obliged to retain data of this kind for the art. 3 n.º 1 purpose: base data always, traffic
and location data only under judicial authorization. -/
def mustRetain (k : DataKind) (judicialAuth : Bool) : Bool :=
  k.isBase || judicialAuth

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 2 (vigor 2024-02-06). Whether data of this kind may be
retained at all: base data yes; traffic/location only with judicial authorization, or as agreed
contractually with the client for commercial purposes, or under a special legal provision. -/
def mayRetain (k : DataKind) (judicialAuth contractual specialLaw : Bool) : Bool :=
  k.isBase || judicialAuth || contractual || specialLaw

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 3 (vigor 2024-02-06). The authorization request is urgent and
must be decided within at most 72 hours. -/
def authDecisionTimely (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 72

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 4 (vigor 2024-02-06). Once the MP has communicated the
submission of the request, the data may not be deleted until the final decision on retention. -/
def deletionAllowed (requestSubmitted finalDecision : Bool) : Bool :=
  !requestSubmitted || finalDecision

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 5 (vigor 2024-02-06). Authorized retention of traffic and
location data continues only while authorized and its unnecessity has not been confirmed. -/
def trafficRetentionContinues (authorizedPeriodRunning unnecessaryConfirmed : Bool) : Bool :=
  authorizedPeriodRunning && !unnecessaryConfirmed

/-- Source: Lei 32/2008 [corpo] art. 6 n.º 6 (vigor 2024-02-06). Providers may access the data only in
cases provided by law or defined contractually with the client. -/
def providerMayAccess (legalCase contractual : Bool) : Bool := legalCase || contractual

theorem art6_base_vs_traffic :
    (∀ k, k.isBase = true → mustRetain k false = true) ∧
    mayRetain .trafficLocation false false false = false := by
  refine ⟨?_, rfl⟩
  intro k h; simp [mustRetain, h]

/-- A retention obligation always implies permission to retain. -/
theorem mustRetain_imp_may (k : DataKind) (a c s : Bool) (h : mustRetain k a = true) :
    mayRetain k a c s = true := by
  cases k <;> cases a <;> simp_all [mustRetain, mayRetain, DataKind.isBase]

theorem deletion_blocked_while_pending : deletionAllowed true false = false := rfl

/-! ## Art. 9 — transmission of the data -/

/-- Person to whom the data relate (art. 9 n.º 3). -/
inductive Subject
  | suspectOrDefendant
  | intermediary
  | victim
  | other
  deriving DecidableEq, Repr

/-- Who requests the authorization. -/
inductive Requester
  | ministerioPublico
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 3 (vigor 2024-02-06). Admissible subject: suspect or
defendant; intermediary with founded reasons to believe he receives/transmits messages to/from them;
victim with effective or presumed consent. -/
def subjectAdmissible (s : Subject) (intermediaryGrounds victimConsent : Bool) : Bool :=
  match s with
  | .suspectOrDefendant => true
  | .intermediary => intermediaryGrounds
  | .victim => victimConsent
  | .other => false

/-- Inputs of a transmission request. -/
structure TransmissionRequest where
  requester : Requester
  reasonedOrderOfInstructionJudge : Bool
  seriousCrime : Bool
  indispensable : Bool
  proofOtherwiseImpossibleOrVeryHard : Bool
  subject : Subject
  intermediaryGrounds : Bool
  victimConsent : Bool
  /-- n.º 4: adequacy, necessity, proportionality (categories, authorities, professional secrecy). -/
  proportionate : Bool

/-- Source: Lei 32/2008 [corpo] art. 9 n.ºs 1–4 (vigor 2024-02-06). Transmission may be authorized only by
reasoned order of the instruction judge, at the request of the MP, in the investigation of serious
crimes, when indispensable or proof would otherwise be impossible or very hard, for an admissible
subject, and respecting adequacy/necessity/proportionality. -/
def transmissionAuthorizable (r : TransmissionRequest) : Bool :=
  r.requester == .ministerioPublico && r.reasonedOrderOfInstructionJudge && r.seriousCrime &&
  (r.indispensable || r.proofOtherwiseImpossibleOrVeryHard) &&
  subjectAdmissible r.subject r.intermediaryGrounds r.victimConsent && r.proportionate

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 5 (vigor 2024-02-06). Cell-location data needed to avert danger
to life or serious physical harm may be obtained under CPP art. 252.º-A regardless of n.ºs 1–4
(`cpp252AEmergency` is an opaque input). -/
def locationObtainable (r : TransmissionRequest) (cpp252AEmergency : Bool) : Bool :=
  transmissionAuthorizable r || cpp252AEmergency

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 7 (vigor 2024-02-06). The authorizing order is notified to
the data subject within at most 10 days of being issued. -/
def notifDeadlineOrdinary (issued : Date) : Date := Date.addDays issued 10

/-- Earlier of two dates by `Date.key`. -/
def dmin (a b : Date) : Date := if a.key ≤ b.key then a else b

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 8 (vigor 2024-02-06). If, in the inquérito, the judge defers
the notification at the MP's request, it is made as soon as the reason ceases or at the latest within
10 days of the order closing that phase. `deferral = some (reasonCeased?, closure)`. -/
def notifDeadline (issued : Date) (deferral : Option (Option Date × Date)) : Date :=
  match deferral with
  | none => notifDeadlineOrdinary issued
  | some (none, closure) => Date.addDays closure 10
  | some (some ceased, closure) => dmin ceased (Date.addDays closure 10)

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 8 (vigor 2024-02-06). Deferral needs an inquérito phase, the
MP's assessment of risk to the investigation, the truth or persons' life/integrity/freedom, and the
judge's grant. -/
def deferralAvailable (inInquerito mpRiskAssessment judgeGrants : Bool) : Bool :=
  inInquerito && mpRiskAssessment && judgeGrants

theorem notif_deferred_bound (issued closure : Date) (ceased : Option Date) :
    (notifDeadline issued (some (ceased, closure))).key ≤ (Date.addDays closure 10).key := by
  cases ceased with
  | none => simp [notifDeadline]
  | some c =>
    simp only [notifDeadline, dmin]
    split <;> omega

/-- Source: Lei 32/2008 [corpo] art. 9 n.º 9 (vigor 2024-02-06). Transmission to other States only within
international judicial cooperation in criminal matters and if they guarantee the EU level of data
protection. -/
def foreignTransmissionAllowed (judicialCooperation equivalentProtection : Bool) : Bool :=
  judicialCooperation && equivalentProtection

/-- Only the MP can trigger an authorizable request. -/
theorem only_mp_requests (r : TransmissionRequest) (h : transmissionAuthorizable r = true) :
    r.requester = .ministerioPublico := by
  cases hr : r.requester <;> simp_all [transmissionAuthorizable]

/-! ## Art. 12 — contra-ordenações -/

/-- Contra-ordenações of art. 12 n.º 1. -/
inductive CoOffence
  | noRetention        -- a) não conservação das categorias do art. 4.º
  | retentionPeriod    -- b) incumprimento do prazo do art. 6.º
  | noTransmission     -- c) não transmissão quando autorizada (art. 9.º)
  | noAuthorizedList   -- d) não envio dos dados do art. 8.º n.º 2
  deriving DecidableEq, Repr

inductive Agent | natural | legal deriving DecidableEq, Repr

/-- Source: Lei 32/2008 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Coima frame in cents:
1 500–50 000 € for natural persons, 5 000–10 000 000 € for legal persons (same for every offence of
n.º 1; attempt and negligence punishable, n.º 3). -/
def coimaFrame : Agent → Cents × Cents
  | .natural => (150000, 5000000)
  | .legal => (500000, 1000000000)

/-- Source: Lei 32/2008 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Attempt and negligence are punishable. -/
def attemptOrNegligencePunishable : Bool := true

/-- Source: Lei 32/2008 [corpo] art. 12 n.º 1 a) (vigor 1900-01-01). Failure to retain data of a kind is
an offence only where retention is due (art. 4 n.º 1 "nos termos previstos na presente lei", read
with art. 6 n.ºs 1–2). -/
def art12aBreach (k : DataKind) (judicialAuth retained : Bool) : Bool :=
  mustRetain k judicialAuth && !retained

/-- Source: Lei 32/2008 [corpo] art. 12 n.º 1 b) (vigor 1900-01-01). Breach of the art. 6 retention
period: base data deleted before the end of the year counted from the conclusion of the
communication. -/
def art12bBreach (k : DataKind) (conclusion deleted : Date) : Bool :=
  k.isBase && deleted.key < (baseRetentionEnd conclusion).key

/-- Source: Lei 32/2008 [corpo] art. 12 n.º 1 c) (vigor 1900-01-01). Not transmitting data whose
transmission was authorized under art. 9. -/
def art12cBreach (authorized transmitted : Bool) : Bool := authorized && !transmitted

theorem art12a_no_breach_without_auth (r : Bool) :
    art12aBreach .trafficLocation false r = false := by
  cases r <;> rfl

theorem coima_legal_max_ratio : (coimaFrame .legal).2 = 200 * (coimaFrame .natural).2 := by decide

theorem coima_frames_overlap :
    (coimaFrame .legal).1 ≤ (coimaFrame .natural).2 ∧
    (coimaFrame .natural).1 < (coimaFrame .legal).1 := by decide

/-! ## Art. 13 — crimes -/

/-- Source: Lei 32/2008 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Maximum prison (days) and maximum
fine (days): up to 2 years or 240 days; both limits doubled when committed by breach of technical
security rules, when it enabled knowledge of personal data, or when it gave a patrimonial benefit. -/
def crimeMax (breachTechRules enabledKnowledge patrimonialBenefit : Bool) : Nat × Nat :=
  let base := (2 * Law.Penal.Frames.year, 240)
  if breachTechRules || enabledKnowledge || patrimonialBenefit then (2 * base.1, 2 * base.2) else base

/-- Source: Lei 32/2008 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Attempt and negligence are punishable. -/
def crimeAttemptOrNegligencePunishable : Bool := true

theorem aggravated_fine_exceeds_cp_rule :
    Law.Penal.Frames.fineMax < (crimeMax true false false).2 ∧
    (crimeMax false false false).2 ≤ Law.Penal.Frames.fineMax := by decide

theorem aggravated_prison_four_years (a b c : Bool) (h : (a || b || c) = true) :
    (crimeMax a b c).1 = 4 * Law.Penal.Frames.year := by
  simp [crimeMax, h, Law.Penal.Frames.year]

/-! ## Art. 14 — procedure and distribution of coimas -/

/-- The conduct types defined in arts. 12 and 13. -/
inductive Conduct
  | contraOrdenacaoArt12
  | crimeArt13
  deriving DecidableEq, Repr

/-- Whether a conduct carries a coima (art. 12 n.º 2) — art. 13 carries prison or fine. -/
def carriesCoima : Conduct → Bool
  | .contraOrdenacaoArt12 => true
  | .crimeArt13 => false

/-- Source: Lei 32/2008 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Literal reading: the CNPD
instructs contra-ordenação proceedings and applies coimas for the «condutas previstas no artigo
anterior», i.e. art. 13. -/
def cnpdCompetentLiteral (c : Conduct) : Bool := c == .crimeArt13

/-- Source: Lei 32/2008 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Corrected reading: the reference is
to the contra-ordenações of art. 12. -/
def cnpdCompetentCorrected (c : Conduct) : Bool := c == .contraOrdenacaoArt12

/-- To the letter of "artigo anterior", no conduct is both under the CNPD's competence and
punished by coima. It shows that the reference is wrong. -/
theorem art14_literal_empty (c : Conduct) :
    (cnpdCompetentLiteral c && carriesCoima c) = false := by
  cases c <;> rfl

/-- To the letter the reference misses the contra-ordenações of art. 12; corrected, it covers
exactly the conducts that carry a coima. -/
theorem art14_literal_misses_art12 :
    cnpdCompetentLiteral .contraOrdenacaoArt12 = false ∧
    ∀ c, cnpdCompetentCorrected c = carriesCoima c := by
  refine ⟨rfl, ?_⟩
  intro c; cases c <;> rfl

/-- Source: Lei 32/2008 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Shares of collected coimas
(milli-percent): 60 % to the State, 40 % to the CNPD. -/
def stateShare : Rate := 60000
/-- Source: Lei 32/2008 [corpo] art. 14 n.º 2 b) (vigor 1900-01-01). CNPD share, 40 %. -/
def cnpdShare : Rate := 40000

/-- The split distributes exactly the amount collected. -/
theorem split_complete (x : Cents) :
    scaled x stateShare + scaled x cnpdShare = x * 100000 := by
  simp only [scaled, stateShare, cnpdShare]; omega

/-! ## Arts. 16–18 — statistics, evaluation, entry into effect -/

/-- Source: Lei 32/2008 [corpo] art. 16 n.º 2 (vigor 2024-02-06). Deadline for sending to the CNPD the
statistics on civil year `y`: 1 March of the following year. -/
def statsDeadline (y : Nat) : Date := ⟨y + 1, 3, 1⟩

/-- Source: Lei 32/2008 [corpo] art. 16 n.ºs 2–3 (vigor 2024-02-06). A statistics submission for year
`y` complies if sent by the deadline and contains no personal data. -/
def statsCompliant (y : Nat) (sent : Date) (containsPersonalData : Bool) : Bool :=
  sent.key ≤ (statsDeadline y).key && !containsPersonalData

/-- Source: Lei 32/2008 [corpo] art. 17 n.º 2 (vigor 2024-02-06). The biennial evaluation report for the
biennium ending in year `endYear` is due to the AR and the Government by 30 June of the following
year. -/
def evaluationReportDeadline (endYear : Nat) : Date := ⟨endYear + 1, 6, 30⟩

/-- Source: Lei 32/2008 [corpo] art. 18 (vigor 1900-01-01). The law produces effects 90 days after
publication of the portaria of art. 7 n.º 3 (publication date is a parameter). -/
def effectsDate (portariaPublished : Date) : Date := Date.addDays portariaPublished 90

end Law.Acts.Lei_32_2008.P007
