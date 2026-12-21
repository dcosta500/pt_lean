import Law.Common

/-!
# Lei 34/2015, Anexo (Estatuto das Estradas da Rede Rodoviária Nacional): contraordenações (batch 014)

## Articles formalized
* 70 (contraordenações): the three classes and their coima frames for natural and legal persons (n.º 1–3),
  reincidência turning any listed infraction into a muito grave one (n.º 3), elevation of the maximum up to the
  economic benefit with the one-third cap (n.º 4), halving of both limits for attempt and negligence (n.º 5).
* 71 (sanções acessórias): the five accessory sanctions, cumulative with the coima "consoante a gravidade"
  (judgment input), maximum two years for b) to e), counted from the trânsito em julgado (n.º 2).
* 74 (destino do produto das coimas): 60 % State / 40 % instructing entity.
* 76 (demolição e reposição): the hearing of 15 days from notification (n.º 3), when the administration may decide
  (n.º 4), demolition avoidable when the work can be legalised (n.º 2), substitution at the infractor's expense on
  non-compliance (n.º 5), no licence needed for those works (n.º 6).
* 79 (despesas da execução coerciva): all expenses, including indemnities and pecuniary sanctions borne by the
  administration, charged to the infractor (n.º 1); voluntary payment within 20 days of notification, otherwise
  execução fiscal on the administration's certificate (n.º 2).

## Modelling choices and readings
* Money in cents. The class of an infraction is given by the alínea it falls under (an input); overlaps between
  alíneas (e.g. 1 b) "acessos ... em violação do artigo 50.º" and 2 e) "acessos diretos às estradas identificadas como
  IP ou IC") are not resolved here: the caller picks the class.
* 70 n.º 3: "reincidência" is a `Bool` input; when set, the muito grave frame applies whatever the base class.
* 70 n.º 5 and n.º 4 are composed in the order: halve (n.º 5) the frame of n.º 1–3, then apply the n.º 4 elevation to
  the resulting maximum. Halving is exact (`Int` division of an even number of cents for all frames in the article).
* 76 and 79: day periods are counted as calendar days with `Date.addDays`; the articles do not say how to count them.
  "prazo razoável" (76 n.º 4) and "a defesa ... não mereça provimento" are inputs.
* 71 n.º 2: duration in whole months, at most 24.
* 74: shares computed exactly (cents × milli-percent); the article gives no rounding rule.

## Findings
* 70 n.º 4: depends on the reading: «este limite pode elevar-se até ao montante do benefício, mas
  sem nunca poder exceder um terço do limite máximo legalmente estabelecido», where the maximum is
  that of the applicable frame of this article.
  - "Este limite" is the subject of "exceder": the elevation is only available when the benefit
    exceeds the maximum, and the raised limit may never exceed one third of that maximum. It is then
    always below the ordinary one, and the power to raise is void (`elevation_never_raises`,
    `elevation_literal_is_noop`).
  - It is the *increase* that is capped at one third (limit ≤ max + max/3, `raisedMaxIncrease`), as
    in the general regime: «não devendo todavia a elevação exceder um terço do limite máximo
    legalmente estabelecido» (DL 433/1982 art. 18 n.º 2). The elevation is real (`readings_differ`).
    No defect.

## Notes (not findings)
* 70 n.º 6 repeats the opening words of n.º 1 ("Sem prejuízo da responsabilidade civil, criminal ou disciplinar") and
  names only n.º 1 and 3, not n.º 2; harmless since n.º 1 already states it.
* The frames escalate consistently: each class's limits are not below the lower class's, for both
  kinds of person (`frames_monotone`), and every frame has min ≤ max, also after halving.

## Left out
The content of the alíneas of 70 n.ºs 1 and 2 (lists of infractions; the class is an input); 70
n.º 6.
-/

namespace Law.Acts.Lei_34_2015.P014

open Law

/-! ## Art. 70 -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 1 (vigor 1900-01-01). Coima frames of the three classes
(leve 500–2500 € / 3000–10 000 €; grave 1500–6000 € / 12 000–24 000 €; muito grave 2500–10 000 € / 15 000–44 890 €). -/
def frame : Gravity → Person → Frame
  | .leve, .singular => ⟨50000, 250000⟩
  | .leve, .coletiva => ⟨300000, 1000000⟩
  | .grave, .singular => ⟨150000, 600000⟩
  | .grave, .coletiva => ⟨1200000, 2400000⟩
  | .muitoGrave, .singular => ⟨250000, 1000000⟩
  | .muitoGrave, .coletiva => ⟨1500000, 4489000⟩

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 3 (vigor 1900-01-01). The infractions of n.º 1 and 2 are muito graves
in case of reincidência; otherwise they keep their base class (n.º 1 leve, n.º 2 grave). -/
def gravity (base : Gravity) (reincidencia : Bool) : Gravity :=
  if reincidencia then .muitoGrave else base

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 5 (vigor 1900-01-01). Attempt and negligence halve both limits. -/
def applicableFrame (base : Gravity) (reincidencia : Bool) (p : Person)
    (tentativa negligencia : Bool) : Frame :=
  let f := frame (gravity base reincidencia) p
  if tentativa || negligencia then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 4 (vigor 1900-01-01). Literal reading: when the calculable benefit
exceeds the maximum and there is no other means to eliminate it, the limit may rise up to the benefit, but the limit
may never exceed one third of the maximum. -/
def raisedMaxLiteral (max benefit : Cents) (otherMeans : Bool) : Cents :=
  if benefit > max && !otherMeans then
    Min.min benefit (max / 3)
  else max

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 4 (vigor 1900-01-01). Alternative reading: the increase above the
maximum may not exceed one third of it. -/
def raisedMaxIncrease (max benefit : Cents) (otherMeans : Bool) : Cents :=
  if benefit > max && !otherMeans then
    Min.min benefit (max + max / 3)
  else max

/-- Source: Lei 34/2015 [anexo] art. 70 n.º 1 (vigor 1900-01-01). A coima is lawful when within the applicable frame
(n.º 1–3, halved under n.º 5), with the maximum as raised under n.º 4 (literal reading, which never exceeds the
ordinary maximum, so the effective maximum is the larger of the two). -/
def coimaLawful (base : Gravity) (reincidencia : Bool) (p : Person) (tentativa negligencia : Bool)
    (benefit : Cents) (otherMeans : Bool) (amount : Cents) : Prop :=
  let f := applicableFrame base reincidencia p tentativa negligencia
  f.min ≤ amount ∧ amount ≤ Max.max f.max (raisedMaxLiteral f.max benefit otherMeans)

instance (base : Gravity) (r : Bool) (p : Person) (t n : Bool) (b : Cents) (o : Bool) (a : Cents) :
    Decidable (coimaLawful base r p t n b o a) := by
  unfold coimaLawful; exact inferInstance

/-- Every frame of the article, plain or halved, has min ≤ max, and all are positive. -/
theorem frames_wellformed :
    ∀ g p t n, let f := applicableFrame g false p t n; 0 < f.min ∧ f.min ≤ f.max := by
  intro g p t n; cases g <;> cases p <;> cases t <;> cases n <;> decide

/-- Classes escalate: leve ≤ grave ≤ muito grave on both limits, for both kinds of person. -/
theorem frames_monotone : ∀ p,
    (frame .leve p).min ≤ (frame .grave p).min ∧ (frame .grave p).min ≤ (frame .muitoGrave p).min ∧
    (frame .leve p).max ≤ (frame .grave p).max ∧ (frame .grave p).max ≤ (frame .muitoGrave p).max := by
  intro p; cases p <;> decide

/-- Reincidência never lowers either limit. -/
theorem reincidencia_not_lighter : ∀ g p,
    (frame g p).min ≤ (frame (gravity g true) p).min ∧ (frame g p).max ≤ (frame (gravity g true) p).max := by
  intro g p; cases g <;> cases p <;> decide

/-- Finding that depends on the reading (n.º 4): if the cap of one third applies to the raised
limit, whenever the elevation is triggered the "raised" limit is strictly below the ordinary maximum
(for any positive maximum). If it applies to the increase, as in DL 433/1982 art. 18 n.º 2, there is
no defect: see `readings_differ`. -/
theorem elevation_never_raises (max benefit : Cents) (hmax : 0 < max) (hb : benefit > max) :
    raisedMaxLiteral max benefit false < max := by
  unfold raisedMaxLiteral
  simp only [Cents] at *
  have : (decide (benefit > max) && !false) = true := by simp [hb]
  rw [if_pos this]
  have h3 : max / 3 < max := Int.ediv_lt_of_lt_mul (by omega) (by omega)
  omega

/-- Same dependence on the reading as `elevation_never_raises`: if the cap applies to the raised
limit, the elevation never changes the effective upper bound of a lawful coima. -/
theorem elevation_literal_is_noop (max benefit : Cents) (o : Bool) (hmax : 0 ≤ max) :
    Max.max max (raisedMaxLiteral max benefit o) = max := by
  unfold raisedMaxLiteral
  simp only [Cents] at *
  split
  · have : max / 3 ≤ max := Int.ediv_le_self 3 hmax
    omega
  · omega

/-- The two readings differ on every frame of the article when the benefit is twice the maximum. -/
theorem readings_differ : ∀ g p,
    let m := (frame g p).max
    raisedMaxLiteral m (2 * m) false < m ∧ m < raisedMaxIncrease m (2 * m) false := by
  intro g p; cases g <;> cases p <;> decide

/-! ## Art. 71 -/

inductive AccessorySanction
  | perdaObjetos | interdicaoProfissao | privacaoFeiras | encerramento | suspensaoLicencas
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Sanctions b) to e) last at most two years from the
trânsito em julgado; a) (loss of objects) has no duration. `none` = no duration limit applies. -/
def maxDurationMonths : AccessorySanction → Option Nat
  | .perdaObjetos => none
  | _ => some 24

/-- Source: Lei 34/2015 [anexo] art. 71 n.º 1 (vigor 1900-01-01). An accessory sanction may be applied only together
with a coima, when the gravity of the infraction warrants it (judgment), and, for b)–e), for at most the n.º 2 maximum. -/
def accessoryLawful (s : AccessorySanction) (withCoima gravityWarrants : Bool) (months : Nat) : Bool :=
  withCoima && gravityWarrants &&
    match maxDurationMonths s with
    | none => true
    | some m => months ≤ m

/-! ## Art. 74 -/

/-- Source: Lei 34/2015 [anexo] art. 74 a) (vigor 1900-01-01). Share of the State: 60 %. -/
def stateRate : Rate := 60000
/-- Source: Lei 34/2015 [anexo] art. 74 b) (vigor 1900-01-01). Share of the instructing entity: 40 %. -/
def instructingRate : Rate := 40000

/-- Source: Lei 34/2015 [anexo] art. 74 (vigor 1900-01-01). Exact split of the proceeds (units of 10⁻⁵ cent). -/
def split (proceeds : Cents) : Int × Int :=
  (scaled proceeds stateRate, scaled proceeds instructingRate)

/-- The split distributes exactly the whole proceeds. -/
theorem split_exhaustive (x : Cents) : (split x).1 + (split x).2 = x * 100000 := by
  simp only [split, scaled, stateRate, instructingRate]; omega

/-! ## Art. 76 -/

/-- Source: Lei 34/2015 [anexo] art. 76 n.º 3 (vigor 1900-01-01). The interested party has 15 days from notification
to respond to the draft demolition / restoration order. -/
def hearingDays : Nat := 15

/-- Source: Lei 34/2015 [anexo] art. 76 n.º 4 (vigor 1900-01-01). The administration may decide demolition or
restoration once the hearing period has run with no response, or the response was rejected; under n.º 2 demolition
(not restoration) is barred when the work can be approved, licensed or authorised. -/
def mayOrder (notified today : Date) (responded defenceRejected : Bool)
    (isDemolition legalisable : Bool) : Bool :=
  let heard := (decide ((notified.addDays hearingDays) ≤ today) && !responded) || (responded && defenceRejected)
  heard && !(isDemolition && legalisable)

/-- Source: Lei 34/2015 [anexo] art. 76 n.º 5 (vigor 1900-01-01). On non-compliance within the fixed period, the
administration may carry out the works itself at the infractor's expense; n.º 6: those works need no licence. -/
def maySubstitute (deadline today : Date) (complied : Bool) : Bool :=
  decide (deadline < today) && !complied

/-- An unresponsive party cannot be overruled before the 15 days have run. -/
theorem no_order_before_hearing (n t : Date) (d l : Bool) (h : t < n.addDays hearingDays) :
    mayOrder n t false false d l = false := by
  simp only [mayOrder]
  have : ¬ (n.addDays hearingDays ≤ t) := by
    intro h'; exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [this]

/-! ## Art. 79 -/

/-- Source: Lei 34/2015 [anexo] art. 79 n.º 1 (vigor 1900-01-01). The infractor owes all expenses of the coercive
execution, including indemnities and pecuniary sanctions the administration had to bear. -/
def amountOwed (expenses indemnities sanctions : Cents) : Cents := expenses + indemnities + sanctions

/-- Source: Lei 34/2015 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Unpaid after 20 days from the infractor's
notification, the amounts are collected in execução fiscal. -/
def toExecucaoFiscal (notified today : Date) (paid : Bool) : Bool :=
  decide (notified.addDays 20 < today) && !paid

end Law.Acts.Lei_34_2015.P014
