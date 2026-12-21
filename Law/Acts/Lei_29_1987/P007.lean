import Law.Common

/-!
# Lei 29/1987 (Estatuto dos Eleitos Locais), batch 007

## Articles formalized
* 2.º: regime of each local elected official (permanência / meio tempo / none); two half-time vereadores
  per permanent one; cumulation for half-time junta members; monthly dispensation hours (n.º 4 a)-d));
  dispensation of deliberative members (n.º 5); employer compensation (n.º 6).
* 4.º: duties; the decidable ones: impediment by interest of the official or of a relative (n.º 2 d)) and the
  ban on contracts with the autarquia save adhesion contracts (n.º 2 e)); the others as `Bool` inputs.
* 6.º: remuneration of officials in permanência: index on the President of the Republic's base salary,
  rounded up to the euro; vereadores 80 %; 14 payments a year; representation expenses 30 % / 20 %, 12 a year.
* 7.º: share of the art. 6 remuneration by accumulation situation (100 % / 50 % of the base value).
* 10.º: senhas de presença: eligibility and 3 % / 2,5 % / 2 % of the mayor's base value.
* 14.º: 30 days of annual leave for permanência / meio tempo.
* 16.º n.º 2: who issues the special identity card.
* 17.º: accident insurance; floor of 50 x monthly remuneration for executive members in permanência.

## Modelling choices and readings
* The PR base salary is a parameter (`prBase`, cents). Rates are milli-percent (1 % = 1000).
* 6 n.º 2 «arredondado para a unidade de euro imediatamente superior» is read as the ceiling to a whole euro
  (an amount already in whole euros is kept). The 80 % of n.º 3 and the 30 % / 20 % of n.º 4 are kept exact
  (units of 10⁻⁵ cent): the statute does not say how to round them.
* 7 n.º 1 b): 50 % «do valor de base da remuneração», i.e. of the monthly remuneration of the official's
  office under art. 6 n.º 2-3; the treatment of the subsidies and representation expenses in that case is
  left out (the text does not say). 7 n.º 1 d) is modelled as a flag that other remuneration cannot be
  cumulated. 7 n.º 2 (copyright income is not accumulation) is applied before classifying.
* 4 n.º 2 d): relatives are given by the kind of tie (spouse, economia comum, straight line kinship/affinity,
  collateral of degree k); only collateral up to the 2nd degree is covered.
* «Interesse», «justiça e imparcialidade», «quando o exija a sua participação» are `Bool` inputs.

## Findings
* `dispensa_overlap_at_20000`: depends on the reading. Art. 2 n.º 4 b) covers the «freguesias de
  20000 ou mais eleitores» and c) those «com mais de 5000 e até 20000 eleitores».
  - "Até 20000" is inclusive (the usual reading): a freguesia with exactly 20 000 voters is in both,
    which give its two members 24 h and 16 h, and no rule of the act says which prevails.
  - As b) expressly includes the 20 000, c) runs up to that number, exclusive: only b) applies. No
    defect. No theorem encodes this reading.

## Notes (not findings)
* 2 n.º 6 gives employer compensation for dispensations under n.os 2, 3 and 4 but not n.º 5 (deliberative
  members): `no_compensation_for_deliberative`. Possibly deliberate; not claimed.
* 10 n.º 1 grants senhas to every local elected official not in permanência / meio tempo, but n.º 2 fixes the
  amount only for municipal assembly members and vereadores (`senhaRate` returns `none` for parish bodies);
  other provisions outside this batch may fill it (not read).
* 16 n.º 1 (model to be approved within 60 days of publication in 1987) is a spent instruction, not modelled.
* 6 n.º 2 b) leaves no gap or overlap: `presidentIndex` is total and monotone in voters.

## Left out
Art. 7 n.º 1 b), the subsidies and representation expenses (the text does not say); art. 16 n.º 1
(spent instruction).
-/

namespace Law.Acts.Lei_29_1987.P007

open Law

/-! ## Art. 2 -/

/-- Kinds of local office relevant to the statute. -/
inductive Office where
  | presidenteCamara
  | vereador
  | presidenteJunta
  | membroJunta            -- other executive member of a junta de freguesia
  | presidenteAM           -- presidente da assembleia municipal
  | secretarioAM
  | membroAM
  | membroAF               -- member of an assembleia de freguesia
  deriving DecidableEq, Repr

/-- Executive bodies (câmara, junta) vs deliberative (assembleias). -/
def Office.executive : Office → Bool
  | .presidenteCamara | .vereador | .presidenteJunta | .membroJunta => true
  | _ => false

inductive Regime where
  | permanencia
  | meioTempo
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 1 (vigor 2023-01-01). Who is in permanência: mayors always; vereadores
when the law allots them (`vereadorPermanente`); junta members in full time (`juntaTempoInteiro`); half-time per
n.º 2 / n.º 3 (`meioTempo`). -/
def regime (o : Office) (vereadorPermanente juntaTempoInteiro meioTempo : Bool) : Regime :=
  match o with
  | .presidenteCamara => .permanencia
  | .vereador => if vereadorPermanente then .permanencia else if meioTempo then .meioTempo else .none
  | .presidenteJunta | .membroJunta =>
      if juntaTempoInteiro then .permanencia else if meioTempo then .meioTempo else .none
  | _ => .none

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 2 (vigor 2023-01-01). Two half-time vereadores count as one in
permanência: the chosen split (full, half) fits the allotment `permanentAllowed` iff 2·full + half ≤ 2·allowed. -/
def halfTimeSplitAllowed (permanentAllowed full half : Nat) : Bool :=
  2 * full + half ≤ 2 * permanentAllowed

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 3 (vigor 2023-01-01). A half-time junta member may cumulate other
(public or private, paid or unpaid) functions, subject to written notice to the employer. -/
def juntaHalfTimeMayCumulate (o : Office) (r : Regime) (writtenNotice : Bool) : Bool :=
  (o == .presidenteJunta || o == .membroJunta) && r == .meioTempo && writtenNotice

/-- Size class of a freguesia for art. 2 n.º 4 b)-d). Literal conditions, which may overlap. -/
def fregCondB (voters : Nat) : Bool := voters ≥ 20000
def fregCondC (voters : Nat) : Bool := 5000 < voters && voters ≤ 20000
def fregCondD (voters : Nat) : Bool := !(fregCondB voters) && !(fregCondC voters)

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 4 (vigor 2023-01-01). Monthly dispensation hours for executive
members not in permanência / meio tempo (prior notice to the employer). Freguesias: (president hours,
number of other members, hours each) under the literal b), c), d). `none` if not entitled. -/
structure FregDispensa where
  presidentHours : Nat
  members : Nat
  memberHours : Nat
  deriving DecidableEq, Repr

def dispensaB : FregDispensa := ⟨32, 2, 24⟩
def dispensaC : FregDispensa := ⟨32, 2, 16⟩
def dispensaD : FregDispensa := ⟨32, 1, 16⟩

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 4 a) (vigor 2023-01-01). Vereadores not in permanência / meio tempo:
up to 32 hours a month each, given prior notice. -/
def vereadorDispensaHours (r : Regime) (priorNotice : Bool) : Nat :=
  if r == .none && priorNotice then 32 else 0

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 4 b) c) d) (vigor 2023-01-01). All parish tables applicable to a
freguesia with `voters` voters, read literally. -/
def fregDispensaApplicable (voters : Nat) : List FregDispensa :=
  (if fregCondB voters then [dispensaB] else []) ++
  (if fregCondC voters then [dispensaC] else []) ++
  (if fregCondD voters then [dispensaD] else [])

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 5 (vigor 2023-01-01). Members of deliberative / consultive bodies are
dispensed when their participation in acts of office (meetings, official acts) requires it, on prior notice. -/
def deliberativeDispensed (o : Office) (participationRequires priorNotice : Bool) : Bool :=
  !o.executive && participationRequires && priorNotice

/-- Which dispensation / regime ground is in play for an employer's claim. -/
inductive DispensaGround where
  | n2 | n3 | n4 | n5
  deriving DecidableEq, Repr

/-- Source: Lei 29/1987 [decreto] art. 2 n.º 6 (vigor 2023-01-01). Employers of officials under n.os 2, 3 and 4
are entitled to compensation for the charges of the dispensations. -/
def employerCompensated : DispensaGround → Bool
  | .n2 | .n3 | .n4 => true
  | .n5 => false

/-- Finding that depends on the reading: if «até 20000» is inclusive, at exactly 20 000 voters both
n.º 4 b) and c) apply and give different hours. If c) stops before the number that b) expressly
includes, there is no defect. -/
theorem dispensa_overlap_at_20000 :
    fregDispensaApplicable 20000 = [dispensaB, dispensaC] ∧ dispensaB.memberHours ≠ dispensaC.memberHours := by
  decide

/-- Apart from 20 000, exactly one table applies. -/
theorem dispensa_unique_elsewhere (v : Nat) (h : v ≠ 20000) :
    (fregDispensaApplicable v).length = 1 := by
  by_cases h1 : 20000 ≤ v
  · have h3 : ¬ v ≤ 20000 := by omega
    simp [fregDispensaApplicable, fregCondB, fregCondC, fregCondD, h1, h3]
  · by_cases h2 : 5000 < v
    · have h3 : v ≤ 20000 := by omega
      simp [fregDispensaApplicable, fregCondB, fregCondC, fregCondD, h1, h2, h3]
    · simp [fregDispensaApplicable, fregCondB, fregCondC, fregCondD, h1, h2]

/-- Note: n.º 5 dispensations carry no employer compensation under n.º 6. -/
theorem no_compensation_for_deliberative : employerCompensated .n5 = false := rfl

/-- The half-time option never lets the câmara exceed the permanent allotment in full-time equivalents. -/
theorem halfTime_equivalent (a f h : Nat) (hok : halfTimeSplitAllowed a f h = true) : 2 * f + h ≤ 2 * a := by
  simpa [halfTimeSplitAllowed] using hok

/-! ## Art. 4 -/

/-- Tie between the official and the person with the interest. -/
inductive Tie where
  | self
  | spouse
  | economiaComum
  | straightLine            -- parente ou afim em linha recta, any degree
  | collateral (deg : Nat)  -- parente ou afim na linha colateral, degree `deg`
  | represented             -- the official acts as representative / gestor de negócios
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 29/1987 [decreto] art. 4 n.º 2 d) (vigor 1900-01-01). Persons whose interest bars the official
from intervening: himself, a represented person, spouse, straight-line relatives/affines, collateral up to the
2nd degree, persons in economia comum. -/
def tieCovered : Tie → Bool
  | .self | .spouse | .economiaComum | .straightLine | .represented => true
  | .collateral k => 1 ≤ k && k ≤ 2
  | .other => false

/-- Source: Lei 29/1987 [decreto] art. 4 n.º 2 d) (vigor 1900-01-01). Impediment: the official may not intervene
in a procedure, act or contract, nor in presenting, discussing or voting a matter, where a covered person has
an interest or intervention. -/
def impedido (t : Tie) (hasInterest : Bool) : Bool := hasInterest && tieCovered t

/-- Source: Lei 29/1987 [decreto] art. 4 n.º 2 e) (vigor 1900-01-01). The official may not contract with the
autarquia, save adhesion contracts. -/
def contractAllowed (isAdhesion : Bool) : Bool := isAdhesion

/-- Source: Lei 29/1987 [decreto] art. 4 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Compliance with the duties; the
judgment-based ones are `Bool` inputs. -/
structure DutyFacts where
  legality : Bool          -- 1) a) b)
  justImpartial : Bool     -- 1) c)
  publicInterest : Bool    -- 2) a) b)
  noPrivatePatronage : Bool -- 2) c)
  intervenes : Bool        -- 2) d): did intervene
  tie : Tie
  hasInterest : Bool
  contractsWithAutarquia : Bool
  adhesion : Bool
  noMisuseOfInformation : Bool -- 2) f)
  attendsMeetings : Bool   -- 3) a)
  attendsRepresentations : Bool -- 3) b)

def compliant (d : DutyFacts) : Bool :=
  d.legality && d.justImpartial && d.publicInterest && d.noPrivatePatronage &&
  !(d.intervenes && impedido d.tie d.hasInterest) &&
  (!d.contractsWithAutarquia || contractAllowed d.adhesion) &&
  d.noMisuseOfInformation && d.attendsMeetings && d.attendsRepresentations

/-- Collateral relatives of the 3rd degree (uncles, nephews) do not trigger the impediment. -/
theorem third_degree_collateral_not_covered : impedido (.collateral 3) true = false := rfl

/-! ## Art. 6 -/

/-- Municipality class for art. 6 n.º 2. -/
structure Municipality where
  lisboaOuPorto : Bool
  voters : Nat

/-- Source: Lei 29/1987 [decreto] art. 6 n.º 2 (vigor 2005-10-01). Index on the PR base salary (milli-percent):
Lisboa/Porto 55 %, ≥ 40 000 voters 50 %, > 10 000 and < 40 000 45 %, others 40 %. -/
def presidentIndex (m : Municipality) : Rate :=
  if m.lisboaOuPorto then 55000
  else if m.voters ≥ 40000 then 50000
  else if 10000 < m.voters then 45000
  else 40000

/-- Ceiling of a nonnegative amount in 10⁻⁵ cent to whole euros, result in cents. -/
def ceilEuro (x : Int) : Cents := ((x + 9999999) / 10000000) * 100

/-- Source: Lei 29/1987 [decreto] art. 6 n.º 2 (vigor 2005-10-01). Mayor's monthly base value: index × PR base
salary, rounded up to the euro. -/
def presidentBase (prBase : Cents) (m : Municipality) : Cents :=
  ceilEuro (scaled prBase (presidentIndex m))

/-- Source: Lei 29/1987 [decreto] art. 6 n.º 3 (vigor 2005-10-01). Vereadores in permanência: 80 % of the mayor's
base value. Mayor: 100 %. Exact, in units of 10⁻⁵ cent. -/
def monthlyRemunerationScaled (o : Office) (prBase : Cents) (m : Municipality) : Int :=
  match o with
  | .presidenteCamara => scaled (presidentBase prBase m) 100000
  | .vereador => scaled (presidentBase prBase m) 80000
  | _ => 0

/-- Source: Lei 29/1987 [decreto] art. 6 n.º 1 (vigor 2005-10-01). Monthly remuneration plus two extraordinary
subsidies of the same amount (June, November): 14 payments a year. -/
def annualRemunerationScaled (monthly : Int) : Int := 14 * monthly

/-- Source: Lei 29/1987 [decreto] art. 6 n.º 4 (vigor 2005-10-01). Representation expenses: 30 % (mayor) /
20 % (vereadores) of the remuneration, paid 12 times a year. Returns the annual amount scaled by a further
10⁵ (milli-percent of an already scaled value). -/
def representationAnnualScaled (o : Office) (prBase : Cents) (m : Municipality) : Int :=
  let r : Rate := match o with
    | .presidenteCamara => 30000
    | .vereador => 20000
    | _ => 0
  12 * (monthlyRemunerationScaled o prBase m * r)

theorem presidentIndex_mono (a b : Nat) (h : a ≤ b) :
    presidentIndex ⟨false, a⟩ ≤ presidentIndex ⟨false, b⟩ := by
  simp only [presidentIndex]
  repeat' split
  all_goals first | decide | omega

/-- Lisboa/Porto always get the top index. -/
theorem lisboa_porto_top (m : Municipality) (v : Nat) : presidentIndex m ≤ presidentIndex ⟨true, v⟩ := by
  simp only [presidentIndex]
  repeat' split
  all_goals simp_all

/-- Rounding up never lowers the amount (in cents ×10⁵ vs exact). -/
theorem ceilEuro_ge (x : Int) : x ≤ ceilEuro x * 100000 := by
  simp only [ceilEuro, Cents]; omega

theorem vereador_below_president (p : Cents) (m : Municipality) (hp : 0 ≤ p) :
    monthlyRemunerationScaled .vereador p m ≤ monthlyRemunerationScaled .presidenteCamara p m := by
  simp only [Cents] at *
  have : 0 ≤ presidentBase p m := by
    have hi : 0 ≤ presidentIndex m := by
      simp only [presidentIndex]; repeat' split
      all_goals decide
    have hx : 0 ≤ p * presidentIndex m := Int.mul_nonneg hp hi
    simp only [presidentBase, ceilEuro, scaled, Cents] at *
    exact Int.mul_nonneg (Int.ediv_nonneg (by omega) (by decide)) (by decide)
  simp only [monthlyRemunerationScaled, scaled]
  exact Int.mul_le_mul_of_nonneg_left (by decide) this

/-! ## Art. 7 -/

inductive Accumulation where
  | exclusive              -- only autárquico functions, or unpaid private functions
  | paidPrivate            -- b)
  | otherPublicNotHeld     -- d) other public / SEE not held by the municipality
  deriving DecidableEq, Repr

/-- Source: Lei 29/1987 [decreto] art. 7 n.º 2 (vigor 2007-01-01). Copyright income is not accumulation: classify
paid private activity whose only income is from author's rights as exclusive. -/
def classify (paidPrivate onlyCopyright otherPublic : Bool) : Accumulation :=
  if otherPublic then .otherPublicNotHeld
  else if paidPrivate && !onlyCopyright then .paidPrivate
  else .exclusive

/-- Source: Lei 29/1987 [decreto] art. 7 n.º 1 (vigor 2007-01-01). Share (milli-percent) of the art. 6 base
value received: a) 100 %; b) 50 % of the base value (social benefits kept in full); d) the art. 6 remuneration
only (no other remuneration may be cumulated). -/
def remunerationShare : Accumulation → Rate
  | .exclusive => 100000
  | .paidPrivate => 50000
  | .otherPublicNotHeld => 100000

/-- Source: Lei 29/1987 [decreto] art. 7 n.º 1 d) (vigor 2007-01-01). In case d) the other public entity's
remuneration may not be received alongside. -/
def otherRemunerationAllowed : Accumulation → Bool
  | .otherPublicNotHeld => false
  | _ => true

/-- Source: Lei 29/1987 [decreto] art. 7 n.º 4 (vigor 2007-01-01). Mayors / vereadores in permanência not in
exclusivity must deal with their matters during public office hours. -/
def mustActInOfficeHours (o : Office) (a : Accumulation) : Bool :=
  (o == .presidenteCamara || o == .vereador) && a != .exclusive

theorem copyright_keeps_full_share (otherPublic : Bool) (h : otherPublic = false) :
    remunerationShare (classify true true otherPublic) = 100000 := by
  subst h; rfl

/-! ## Art. 10 -/

/-- Source: Lei 29/1987 [decreto] art. 10 n.º 1 (vigor 2024-01-01). Entitled to a senha for each ordinary or
extraordinary meeting of the body or its committees attended and participated in, if not in permanência /
meio tempo. -/
def senhaEntitled (r : Regime) (attendedAndParticipated : Bool) : Bool :=
  r == .none && attendedAndParticipated

/-- Source: Lei 29/1987 [decreto] art. 10 n.º 2 (vigor 2024-01-01). Rate of each senha on the mayor's base value:
3 % presidente AM, 2,5 % secretários, 2 % other AM members and vereadores; `none` for bodies not listed. -/
def senhaRate : Office → Option Rate
  | .presidenteAM => some 3000
  | .secretarioAM => some 2500
  | .membroAM | .vereador => some 2000
  | _ => none

/-- Source: Lei 29/1987 [decreto] art. 10 n.º 1 n.º 2 (vigor 2024-01-01). Total of senhas for `meetings`
qualifying meetings (exact, 10⁻⁵ cent). -/
def senhasTotal (o : Office) (r : Regime) (mayorBase : Cents) (meetings : Nat) : Int :=
  match senhaRate o with
  | some rate => if r == .none then meetings * scaled mayorBase rate else 0
  | none => 0

/-- Parish assembly members are entitled under n.º 1 but get no rate from n.º 2. -/
theorem senha_rate_gap : senhaEntitled .none true = true ∧ senhaRate .membroAF = none := ⟨rfl, rfl⟩

/-! ## Art. 14, 16, 17 -/

/-- Source: Lei 29/1987 [decreto] art. 14 (vigor 1900-01-01). 30 days of annual leave for officials in
permanência or meio tempo; no entitlement under this article otherwise. -/
def annualLeaveDays : Regime → Nat
  | .permanencia | .meioTempo => 30
  | .none => 0

inductive CardIssuer where
  | presidenteAM
  | presidenteCamara
  deriving DecidableEq, Repr

/-- Source: Lei 29/1987 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The special identity card is issued by the
presidente da assembleia municipal for deliberative bodies and the presidente da câmara for executive ones. -/
def cardIssuer (o : Office) : CardIssuer :=
  if o.executive then .presidenteCamara else .presidenteAM

/-- Source: Lei 29/1987 [decreto] art. 17 n.º 1 n.º 2 (vigor 1900-01-01). The insurance value fixed by the body
is lawful iff, for executive members in permanência, it is at least 50 × the monthly remuneration. -/
def insuranceValueLawful (o : Office) (r : Regime) (monthly value : Cents) : Bool :=
  if o.executive && r == .permanencia then decide (value ≥ 50 * monthly) else true

theorem insurance_floor (o : Office) (monthly value : Cents) (he : o.executive = true)
    (h : insuranceValueLawful o .permanencia monthly value = true) : 50 * monthly ≤ value := by
  simp [insuranceValueLawful, he] at h; omega

end Law.Acts.Lei_29_1987.P007
