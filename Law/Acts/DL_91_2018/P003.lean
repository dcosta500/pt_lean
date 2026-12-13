import Law.Common

/-!
# DL 91/2018 (Regime Jurídico dos Serviços de Pagamento e da Moeda Eletrónica), part 3: arts. 148, 150-154, 156, 162

## Articles formalized
* **Art. 148** (vigor 2023-08-09): payment service providers must give access to alternative dispute resolution for
  disputes whose value is at most the "alçada dos tribunais de 1.ª instância".
* **Art. 150** (vigor 2025-12-24): coima frames for "infrações graves" (n.º 1) and the routing of n.ºs 2 to 4 to other acts.
* **Art. 151** (vigor 2025-12-24): coima frames for "infrações especialmente graves".
* **Art. 152** (vigor 1900-01-01): accessory sanctions and their duration bounds.
* **Art. 153** (vigor 2025-12-24): raising of the maximum coima (double the economic benefit; 10 % of turnover).
* **Art. 154** (vigor 1900-01-01): attempt and negligence.
* **Art. 156** (vigor 1900-01-01): publication of the decision by the Banco de Portugal.
* **Art. 162** (vigor 1900-01-01): start of the security measures of arts. 104 to 107, 18 months after a delegated act enters into force.

## Modelling choices and readings
* Money is `Cents`. The maximum of a coima after art. 153 may be a percentage of turnover or double a benefit, so frames
  are kept in `Scaled` units (10^-5 cent, `Law.scaled`) and no rounding is invented.
* The lists of conducts in arts. 150 n.º 1 and 151 are not enumerated letter by letter: the rule that matters
  computationally is the frame, selected by `Severity` and by the kind of agent (`pessoa coletiva` / `pessoa singular`).
  Which conduct is in which severity class is an input (the caller chooses `Severity`). Arts. 150 n.ºs 2, 3, 4 punish
  under other acts (DL 204/2008 art. 9; DL 57/2008 art. 21), whose frames are not in the text: `Offence.ownFrame` is `none`.
* Art. 153: "O limite máximo da coima é elevado ao maior dos seguintes valores". Two readings are defined:
  `raisedMax` (the maximum is never lowered: greatest of the ordinary maximum and the applicable values) and
  `raisedMaxLiteral` (the new maximum is the greater of values (a) and (b) only). They differ when double the benefit is
  below the ordinary maximum (`art153_literal_can_lower`). The text says "elevado", so `raisedMax` is the reading used by `punishment`.
  Alínea (a) applies "se tal benefício puder ser determinado" (`Option`); alínea (b) applies only to the offence of
  151 yy (`restrictiveMeasuresCheck`) and needs the annual turnover. The reference "sem prejuízo da alínea b) do n.º 1 do artigo anterior"
  (art. 152 n.º 1 b), apprehension and loss of the economic product) is not modelled: it concerns another sanction, not the amount.
* Art. 154 n.º 3 (negligence) halves "o limite máximo da coima prevista para a infração". Two orders w.r.t. art. 153 are defined:
  `HalveAfterRaise` (halve the raised maximum) and `HalveBeforeRaise` (halve the ordinary maximum, then raise). They differ
  (`art154_orders_differ`). `punishment` takes the order as a parameter. Art. 154 n.º 2 (attempt): same frame as the consummated
  offence, "especialmente atenuada"; the mitigation rule is in the general regime and not in this text, so it is a flag
  (`specialMitigation`) on the result.
* Art. 152: sanctions are optional ("podem"); durations are in months. "Até três anos" for the interdiction is read as
  strictly positive up to 36 months. Art. 152 n.º 2 (form of publication at the infractor's expense, in the most suitable newspaper) is a
  judgment on adequacy and is not modelled.
* Art. 156 n.º 1: publication is allowed only for convictions under 150 n.ºs 1, 2 and 151, after the period for judicial challenge has
  elapsed; if the decision was challenged the publication must say so. Art. 156 n.º 3 facts ("põe gravemente em causa a estabilidade",
  "danos desproporcionais") are `Bool` inputs. Art. 156 n.º 5: the retention period is five years from the publication date when it was published
  while challenged, and otherwise from the date the decision became final ("consoante os casos" is read this way); a shorter data-protection
  period (in years) is an optional input. The end date is the same day and month, `years` later; no rule for 29 February is invented.
* Art. 162: "18 meses após a data de entrada em vigor" is the same day of the month 18 months later; when that day does not exist
  the last day of that month (a reading, borrowed only to keep the date valid). The measures apply on and after that date. Art. 162 covers arts. 104 to 107 only.

## Findings
None. The two readings of arts. 153 and 154 are differences of reading, not defects.

## Left out
The letter-by-letter lists of arts. 150 and 151, art. 150 n.º 1 aa) residual clause, art. 156 n.º 6 (reference to the RGICSF),
and the "alçada" figure of art. 148 (a parameter).
-/

namespace Law.Acts.DL_91_2018.P003

open Law

/-! ## Art. 148 -/

/-- Source: DL 91/2018 [anexo] art. 148 (vigor 2023-08-09). A dispute is within the duty to offer alternative dispute resolution when its value is at most the alçada of the first-instance courts (a parameter). -/
def adrDutyApplies (disputeValue alcada : Cents) : Bool := decide (disputeValue ≤ alcada)

/-- Source: DL 91/2018 [anexo] art. 148 (vigor 2023-08-09). The provider complies when, for every dispute within the duty, it gives users access to effective and adequate ADR (offered in the terms of art. 144, and the dispute is about the EU law of art. 1 n.º 2). -/
def adrCompliant (disputeValue alcada : Cents) (aboutArt1Law offersEffectiveAdequateAdr : Bool) : Bool :=
  !(adrDutyApplies disputeValue alcada && aboutArt1Law) || offersEffectiveAdequateAdr

theorem adr_no_duty_above_alcada (v a : Cents) (h : a < v) : adrDutyApplies v a = false := by
  simp [adrDutyApplies]; omega

/-! ## Arts. 150, 151: frames -/

/-- Kind of agent: "pessoa coletiva" or "pessoa singular". -/
inductive AgentKind | pessoaColetiva | pessoaSingular
  deriving DecidableEq, Repr

/-- Severity class of an offence: art. 150 n.º 1 (grave) or art. 151 (especialmente grave). -/
inductive Severity | grave | especialmenteGrave
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 150 n.º 1 (vigor 2025-12-24). Grave: € 3000 to € 1 500 000 for legal persons, € 1000 to € 500 000 for natural persons. -/
def graveFrame : AgentKind → Frame
  | .pessoaColetiva => ⟨300000, 150000000⟩
  | .pessoaSingular => ⟨100000, 50000000⟩

/-- Source: DL 91/2018 [anexo] art. 151 (vigor 2025-12-24). Especialmente grave: € 10 000 to € 5 000 000 for legal persons, € 4000 to € 5 000 000 for natural persons. -/
def especialFrame : AgentKind → Frame
  | .pessoaColetiva => ⟨1000000, 500000000⟩
  | .pessoaSingular => ⟨400000, 500000000⟩

/-- Source: DL 91/2018 [anexo] art. 151 (vigor 2025-12-24). The ordinary frame of the severity class and agent kind (arts. 150 n.º 1 and 151). -/
def baseFrame : Severity → AgentKind → Frame
  | .grave => graveFrame
  | .especialmenteGrave => especialFrame

/-- Where an offence of art. 150 or 151 is punished. -/
inductive Offence
  | art150n1  -- infração grave
  | art150n2  -- punível nos termos do art. 9.º do DL 204/2008
  | art150n3  -- punível nos termos do art. 21.º do DL 57/2008
  | art150n4  -- punível nos termos do art. 21.º do DL 57/2008
  | art151    -- infração especialmente grave
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 150 n.os 1 a 4 (vigor 2025-12-24). The frame set by this regime itself; n.ºs 2, 3, 4 send to DL 204/2008 art. 9 and DL 57/2008 art. 21, whose frames are not in this text (`none`). -/
def Offence.ownFrame : Offence → AgentKind → Option Frame
  | .art150n1, a => some (graveFrame a)
  | .art151, a => some (especialFrame a)
  | _, _ => none

/-- Source: DL 91/2018 [anexo] art. 151 (vigor 2025-12-24). A coima amount is inside the frame of its severity class and agent kind. -/
def inFrame (s : Severity) (a : AgentKind) (c : Cents) : Bool :=
  decide ((baseFrame s a).min ≤ c ∧ c ≤ (baseFrame s a).max)

theorem frames_wellformed (s : Severity) (a : AgentKind) : (baseFrame s a).min ≤ (baseFrame s a).max := by
  cases s <;> cases a <;> decide

/-- Legal persons never have a lower minimum or maximum than natural persons, in both classes. -/
theorem legal_at_least_natural (s : Severity) :
    (baseFrame s .pessoaSingular).min ≤ (baseFrame s .pessoaColetiva).min ∧
    (baseFrame s .pessoaSingular).max ≤ (baseFrame s .pessoaColetiva).max := by
  cases s <;> decide

/-- The grave frame is below the especially grave one at both ends, for each agent kind. -/
theorem grave_below_especial (a : AgentKind) :
    (baseFrame .grave a).min < (baseFrame .especialmenteGrave a).min ∧
    (baseFrame .grave a).max < (baseFrame .especialmenteGrave a).max := by
  cases a <;> decide

/-- For natural persons the especially grave maximum equals that of legal persons (the difference between agents is only in the minimum). -/
theorem especial_same_max : (especialFrame .pessoaSingular).max = (especialFrame .pessoaColetiva).max := by decide

/-- The two classes overlap: a legal person fined € 100 000 is inside both frames, so the amount alone does not reveal the class. -/
theorem frames_overlap : inFrame .grave .pessoaColetiva 10000000 = true ∧ inFrame .especialmenteGrave .pessoaColetiva 10000000 = true := by decide

/-! ## Art. 153: raising of the maximum -/

/-- Amounts in units of 10^-5 cent, so that 10 % of a turnover and double a benefit are exact. -/
abbrev Scaled := Int

/-- Cents as `Scaled` (100 % = 100000 milli-percent-units). -/
def toScaled (c : Cents) : Scaled := scaled c 100000

/-- Source: DL 91/2018 [anexo] art. 153 a) (vigor 2025-12-24). Double the economic benefit (also as avoided losses), if it can be determined. -/
def benefitCap (benefit : Option Cents) : Option Scaled := benefit.map (fun b => scaled b 200000)

/-- Source: DL 91/2018 [anexo] art. 153 b) (vigor 2025-12-24). 10 % of the annual turnover (last approved accounts), only for the offence of failing to check subjection to individual restrictive financial measures. -/
def turnoverCap (restrictiveMeasuresCheck : Bool) (turnover : Option Cents) : Option Scaled :=
  if restrictiveMeasuresCheck then turnover.map (fun t => scaled t 10000) else none

/-- Greatest of the available values. -/
def maxOpt (x y : Option Scaled) : Option Scaled :=
  match x, y with
  | some a, some b => some (max a b)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- Source: DL 91/2018 [anexo] art. 153 (vigor 2025-12-24). Reading used: the maximum is raised, never lowered: greatest of the ordinary maximum and the values of alíneas a) and b) that apply. -/
def raisedMaxS (base : Scaled) (benefit : Option Cents) (restrictive : Bool) (turnover : Option Cents) : Scaled :=
  match maxOpt (benefitCap benefit) (turnoverCap restrictive turnover) with
  | some v => max base v
  | none => base

/-- Source: DL 91/2018 [anexo] art. 153 (vigor 2025-12-24). `raisedMaxS` for an ordinary maximum given in cents. -/
def raisedMax (base : Cents) (benefit : Option Cents) (restrictive : Bool) (turnover : Option Cents) : Scaled :=
  raisedMaxS (toScaled base) benefit restrictive turnover

/-- Source: DL 91/2018 [anexo] art. 153 (vigor 2025-12-24). Literal reading: the new maximum is the greater of values a) and b) alone (the ordinary maximum when neither applies). -/
def raisedMaxLiteral (base : Cents) (benefit : Option Cents) (restrictive : Bool) (turnover : Option Cents) : Scaled :=
  match maxOpt (benefitCap benefit) (turnoverCap restrictive turnover) with
  | some v => v
  | none => toScaled base

theorem raisedMax_ge_base (b : Cents) (ben : Option Cents) (r : Bool) (t : Option Cents) :
    toScaled b ≤ raisedMax b ben r t := by
  unfold raisedMax raisedMaxS
  cases maxOpt (benefitCap ben) (turnoverCap r t) <;> simp [Int.le_max_left]

/-- The literal reading can lower the maximum below the ordinary one (benefit of € 1 against a grave natural-person maximum of € 500 000). -/
theorem art153_literal_can_lower :
    raisedMaxLiteral (graveFrame .pessoaSingular).max (some 100) false none < toScaled (graveFrame .pessoaSingular).max := by
  decide

/-- With a benefit of € 1 000 000 the two readings agree (above the ordinary maximum). -/
theorem art153_readings_agree_high_benefit :
    raisedMaxLiteral (graveFrame .pessoaSingular).max (some 100000000) false none =
    raisedMax (graveFrame .pessoaSingular).max (some 100000000) false none := by decide

/-- A turnover cap never applies outside the restrictive-measures offence. -/
theorem turnoverCap_only_restrictive (t : Option Cents) : turnoverCap false t = none := by
  simp [turnoverCap]

/-! ## Art. 154: attempt and negligence; the resulting frame -/

/-- Order in which art. 154 n.º 3 (halving) meets art. 153 (raising). -/
inductive Order | halveAfterRaise | halveBeforeRaise
  deriving DecidableEq, Repr

/-- The punishable frame: minimum and maximum in `Scaled` units, and whether special mitigation (art. 154 n.º 2) applies. -/
structure Punishment where
  min : Scaled
  max : Scaled
  specialMitigation : Bool
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 154 n.os 1 a 3 (vigor 1900-01-01). Attempt and negligence are punishable; attempt keeps the consummated frame with special mitigation; negligence halves the maximum. Combined with art. 153 in the chosen order. -/
def punishment (s : Severity) (a : AgentKind) (attempt negligent : Bool) (order : Order)
    (benefit : Option Cents) (restrictive : Bool) (turnover : Option Cents) : Punishment :=
  let f := baseFrame s a
  let mx :=
    if negligent then
      match order with
      | .halveAfterRaise => raisedMax f.max benefit restrictive turnover / 2
      | .halveBeforeRaise => raisedMaxS (toScaled f.max / 2) benefit restrictive turnover
    else raisedMax f.max benefit restrictive turnover
  ⟨toScaled f.min, mx, attempt⟩

/-- Source: DL 91/2018 [anexo] art. 154 n.º 3 (vigor 1900-01-01). Negligence without art. 153 factors: the ordinary maximum is halved (exact, the scaled values are even). -/
def negligenceMax (f : Frame) : Scaled := toScaled f.max / 2

theorem negligenceMax_ge_min (s : Severity) (a : AgentKind) :
    toScaled (baseFrame s a).min ≤ negligenceMax (baseFrame s a) := by
  cases s <;> cases a <;> decide

/-- The negligence maximum is exactly half the ordinary one in every frame. -/
theorem negligence_is_half (s : Severity) (a : AgentKind) :
    2 * negligenceMax (baseFrame s a) = toScaled (baseFrame s a).max := by
  cases s <;> cases a <;> decide

/-- The two orders of art. 154 n.º 3 and art. 153 give different maxima: grave, legal person, negligent, benefit of € 10 000 000. -/
theorem art154_orders_differ :
    (punishment .grave .pessoaColetiva false true .halveAfterRaise (some 1000000000) false none).max ≠
    (punishment .grave .pessoaColetiva false true .halveBeforeRaise (some 1000000000) false none).max := by
  decide

/-- Without art. 153 factors the two orders coincide. -/
theorem art154_orders_agree_without_153 (s : Severity) (a : AgentKind) :
    (punishment s a false true .halveAfterRaise none false none).max =
    (punishment s a false true .halveBeforeRaise none false none).max := by
  cases s <;> cases a <;> decide

/-- Attempt does not change the numeric frame, only flags special mitigation. -/
theorem attempt_same_frame (s : Severity) (a : AgentKind) (o : Order) (b : Option Cents) (r : Bool) (t : Option Cents) :
    (punishment s a true false o b r t).min = (punishment s a false false o b r t).min ∧
    (punishment s a true false o b r t).max = (punishment s a false false o b r t).max ∧
    (punishment s a true false o b r t).specialMitigation = true := by
  simp [punishment]

/-! ## Art. 152: accessory sanctions -/

/-- Accessory sanctions of art. 152 n.º 1. -/
inductive Accessory
  | publicacao
  | apreensaoEPerda
  | suspensaoVoto
  | inibicaoCargos
  | interdicaoAtividade
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 152 n.º 1 c), d), e) (vigor 1900-01-01). Duration bounds in months: voting suspension 1 to 10 years; inhibition 6 months to 3 years (art. 150) or 1 to 10 years (art. 151); interdiction up to 3 years (read as positive); publication and forfeiture have no duration. -/
def durationOk (sanction : Accessory) (s : Severity) (months : Nat) : Bool :=
  match sanction with
  | .publicacao | .apreensaoEPerda => false
  | .suspensaoVoto => decide (12 ≤ months ∧ months ≤ 120)
  | .inibicaoCargos =>
    match s with
    | .grave => decide (6 ≤ months ∧ months ≤ 36)
    | .especialmenteGrave => decide (12 ≤ months ∧ months ≤ 120)
  | .interdicaoAtividade => decide (0 < months ∧ months ≤ 36)

/-- Source: DL 91/2018 [anexo] art. 152 n.º 1 (vigor 1900-01-01). Sanctions "podem" be applied together with a coima; it is allowed when the offence is one of arts. 150 and 151 and, for timed sanctions, the duration is within bounds. -/
def accessoryAllowed (sanction : Accessory) (s : Severity) (months : Option Nat) : Bool :=
  match sanction, months with
  | .publicacao, none | .apreensaoEPerda, none => true
  | .publicacao, some _ | .apreensaoEPerda, some _ => false
  | _, none => false
  | _, some m => durationOk sanction s m

/-- The inhibition ranges overlap between 12 and 36 months: 24 months is valid for both classes. -/
theorem inhibition_ranges_overlap :
    durationOk .inibicaoCargos .grave 24 = true ∧ durationOk .inibicaoCargos .especialmenteGrave 24 = true := by decide

/-- A 5-month inhibition is allowed for neither class; 6 months only for grave ones. -/
theorem inhibition_short :
    durationOk .inibicaoCargos .grave 5 = false ∧ durationOk .inibicaoCargos .especialmenteGrave 5 = false ∧
    durationOk .inibicaoCargos .grave 6 = true ∧ durationOk .inibicaoCargos .especialmenteGrave 6 = false := by decide

/-- A grave offence cannot carry an inhibition longer than 3 years, while an especially grave one can. -/
theorem inhibition_cap_grave (m : Nat) (h : 36 < m) : durationOk .inibicaoCargos .grave m = false := by
  simp [durationOk]; omega

/-! ## Art. 156: publication of the decision -/

/-- Source: DL 91/2018 [anexo] art. 156 n.º 1 (vigor 1900-01-01). Only convictions under art. 150 n.ºs 1 and 2 and art. 151 may be published (not 150 n.ºs 3 and 4). -/
def Offence.publishable : Offence → Bool
  | .art150n1 | .art150n2 | .art151 => true
  | .art150n3 | .art150n4 => false

/-- Outcome of the publication analysis. -/
inductive PubStatus | notAllowed | prohibited | mayDefer | mayPublish
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 156 n.os 1, 3, 4 (vigor 1900-01-01). May the Banco de Portugal publish now? Needs a publishable offence and the challenge period elapsed; forbidden when stability or proportionality is gravely at stake (n.º 3), but deferrable if that is expected to end within a reasonable time (n.º 4). -/
def publicationStatus (o : Offence) (challengePeriodElapsed stabilityAtStake disproportionateDamage mayCeaseReasonably : Bool) : PubStatus :=
  if !o.publishable || !challengePeriodElapsed then .notAllowed
  else if stabilityAtStake || disproportionateDamage then
    (if mayCeaseReasonably then .mayDefer else .prohibited)
  else .mayPublish

/-- Source: DL 91/2018 [anexo] art. 156 n.º 1 (vigor 1900-01-01). If the decision was judicially challenged, the publication must expressly mention it. -/
def mustMentionChallenge (challenged : Bool) : Bool := challenged

/-- Source: DL 91/2018 [anexo] art. 156 n.º 2 (vigor 1900-01-01). A court decision confirming, altering or revoking a decision published under n.º 1 must be published. -/
def mustPublishJudgment (publishedUnderN1 judgmentIssued : Bool) : Bool := publishedUnderN1 && judgmentIssued

/-- Source: DL 91/2018 [anexo] art. 156 n.º 5 (vigor 1900-01-01). Years the information stays online: five, or a shorter period imposed by data-protection law. -/
def retentionYears (dataProtectionYears : Option Nat) : Nat :=
  match dataProtectionYears with
  | some y => min 5 y
  | none => 5

/-- Source: DL 91/2018 [anexo] art. 156 n.º 5 (vigor 1900-01-01). Last day of availability: same day and month, retention years after the start (publication date if published while challenged, otherwise the date the decision became final). -/
def availabilityEnd (publicationDate finalDate : Date) (publishedWhileChallenged : Bool) (dataProtectionYears : Option Nat) : Date :=
  let st := if publishedWhileChallenged then publicationDate else finalDate
  ⟨st.y + retentionYears dataProtectionYears, st.m, st.d⟩

theorem retention_at_most_five (d : Option Nat) : retentionYears d ≤ 5 := by
  unfold retentionYears; cases d <;> simp <;> omega

/-- Offences of art. 150 n.ºs 3 and 4 are never published, whatever the circumstances. -/
theorem never_publish_150_3_4 (p s d c : Bool) :
    publicationStatus .art150n3 p s d c = .notAllowed ∧ publicationStatus .art150n4 p s d c = .notAllowed := by
  simp [publicationStatus, Offence.publishable]

/-- Deferral exists only when n.º 3 circumstances hold: without them a publishable, final decision may be published at once. -/
theorem publish_when_no_obstacle (o : Offence) (h : o.publishable = true) (c : Bool) :
    publicationStatus o true false false c = .mayPublish := by
  simp [publicationStatus, h]

/-! ## Art. 162 -/

/-- Date `n` months later, same day; clamped to the last day of the month when it does not exist (reading, see header). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 91/2018 [anexo] art. 162 (vigor 1900-01-01). The date the security measures start: 18 months after the entry into force of the delegated act adopting the regulatory technical standards. -/
def securityMeasuresStart (delegatedActInForce : Date) : Date := addMonths delegatedActInForce 18

/-- Source: DL 91/2018 [anexo] art. 162 (vigor 1900-01-01). The measures of arts. 104 to 107 apply from the start date on. -/
def securityMeasuresApply (art : Nat) (delegatedActInForce today : Date) : Bool :=
  decide (104 ≤ art ∧ art ≤ 107) && decide (securityMeasuresStart delegatedActInForce ≤ today)

theorem security_not_before_start (a : Nat) (d t : Date) (h : t < securityMeasuresStart d) :
    securityMeasuresApply a d t = false := by
  have : ¬ (securityMeasuresStart d ≤ t) := by
    intro h2
    have h1 : t.key < (securityMeasuresStart d).key := h
    have h3 : (securityMeasuresStart d).key ≤ t.key := h2
    omega
  simp [securityMeasuresApply, this]

/-- Example: act in force on 2017-09-13 gives start 2019-03-13 (arbitrary example date, only to exercise the arithmetic). -/
theorem security_example : securityMeasuresStart ⟨2017, 9, 13⟩ = ⟨2019, 3, 13⟩ := by decide

/-- 31 August plus 18 months lands on 28 February (non-leap year), the clamped reading. -/
theorem security_clamp : securityMeasuresStart ⟨2017, 8, 31⟩ = ⟨2019, 2, 28⟩ := by decide

end Law.Acts.DL_91_2018.P003
