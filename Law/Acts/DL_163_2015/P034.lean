import Law.Common

/-!
# DL 163/2015 arts. 22, 28, 29, 30: SERA offences (Reg. (UE) 923/2012) and refusal of air navigation services

## Articles formalized
* 22 (contraordenações aeronáuticas civis under Implementing Regulation (UE) 923/2012, "SERA"): the class of every
  live alínea of n.º 1 (muito graves, a) to y)), n.º 2 (graves, a) to ww), k) revoked) and n.º 3 (leves, a) to qq));
  and the operative conditions of the alíneas that carry a decidable split or a number: anti-collision lights at night
  vs other lights (1 l / 3 a), dropping objects (1 c / 2 a), airspace classes A-E vs F-G (1 m / 2 pp), signal A1-2
  (2 v / 3 d), VFR transonic/supersonic and above FL 195 (2 s), VFR in a control zone below minima (2 q), change of
  radiotelephony call sign (2 ss), heavy-balloon cloud/visibility rule (2 ff), balloons below 300 m over populated areas
  (2 gg), balloon notifications (2 kk / 3 w, 2 ll / 3 aa, 3 y / 3 z), position reporting of heavy balloons above and
  below 18 000 m (2 mm / 2 nn / 3 cc / 3 dd), information one hour before descent (3 ee), antenna pennants (3 v).
* 28: refusal of service for unpaid terminal charges (≥ 3 monthly invoices or debt > 10 000 €).
* 29: refusal, at EUROCONTROL's request and under a prior agreement, for unpaid route charges (≥ 3 invoices or
  debt > 50 000 €), extending to route and terminal zones.
* 30: prior notice (fax and e-mail, else registered letter with AR), 15 consecutive days from receipt to pay, immediate
  refusal afterwards, deemed receipt on the normal date when not timely received, information of aerodrome operators.

## Modelling choices and readings
* Art. 22: alíneas are identified by their letter string per número; `gravity n al` gives the class, `none` for a
  revoked or non-existent alínea. The fine frames belong to DL 10/2004 and are not restated. The content of the SERA
  rules themselves (e.g. VFR minima of table S5-1) is outside the DB text and enters as `Bool` inputs.
* Heights/altitudes in metres, durations in minutes, all `Nat`. "inferior a X" is `< X`, "superior a X" is `> X`,
  "não superiores a 15 m" is `≤ 15`, "inferior ou igual a 18 000 m" is `≤ 18000`.
* 3 dd: the reporting interval above 18 000 m is 24 h unless ATS required a shorter interval, then that interval.
* 3 z: the change must be communicated ≥ 6 h before the estimated launch, or ≥ 30 min before the planned start when
  the operation is research on solar/cosmic disturbances with a time-critical element (`timeCritical` input).
* Arts. 28/29: debt in cents, including late-payment interest (the text counts «dívida vencida por essas taxas e
  respetivos juros de mora»). Refusal is a faculty («podem recusar»).
* Art. 30: days are day numbers (`Date.toDays`). The 15 «dias seguidos» are counted from the day after receipt (the
  day of receipt is not counted), so the last day to pay is `receipt + 15` and refusal is possible from `receipt + 16`.
  No rule for a period ending on a holiday is applied (the article states none). Payment means payment of the whole
  debt notified («pagamento da dívida»).
* 30 n.º 3: a notice not timely received is deemed made on the date it would normally have been received; a notice
  actually received earlier than that counts from its actual receipt.

## Findings
None.

## Notes (not findings)
* 22 n.º 1 k) ends with "." although l) to y) follow, and n.º 2 b) reads «na da alínea b)»: drafting slips from
  successive amendments, no effect.
* Gradations are consistent: failing to notify a balloon flight at all is grave (2 kk) while late notification is leve
  (3 w) (`balloonNotice_gradation`); position tracking (first part of 6.1/6.2) is grave while the periodic report
  (second part) is leve; the 18 000 m line splits 6.1 and 6.2 with no gap and no overlap (`altitudeBands_partition`).
* 30 n.º 2 makes refusal mandatory («é imediatamente recusada») once the notice of n.º 1 was sent and the debt is
  unpaid, while 28/29 only allow it («podem»): the provider's discretion is exercised when it decides to notify.
* 30 n.º 2, read literally (whole debt), still leads to refusal after a partial payment that removed the ground of
  art. 28 (`partialPayment_literal_refusal`); read together with n.º 1 «Nas situações previstas nos artigos 28.º e
  29.º», the ground must still exist. Both readings are encoded; this is an interpretive point, not a finding.
* Art. 29 refusal reaches services in both the route and the terminal charging zones, so route-charge debt alone
  can lead to refusal of terminal services; art. 28 names no zone limit for the refused services. Deliberate.

## Left out
The SERA standards themselves and the coima amounts (DL 10/2004); the content of the prior agreement with EUROCONTROL.
-/

namespace Law.Acts.DL_163_2015.P034

open Law

/-! ## Article 22 — classification -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 22 n.º 1 (vigor 2020-11-05). Live alíneas of n.º 1 (muito graves). -/
def muitoGraveAlineas : List String :=
  ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y"]

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 (vigor 2020-11-05). Live alíneas of n.º 2 (graves); k) is «(Revogada)». -/
def graveAlineas : List String :=
  ["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z",
   "aa","bb","cc","dd","ee","ff","gg","hh","ii","jj","kk","ll","mm","nn","oo","pp","qq","rr","ss","tt","uu",
   "vv","ww"]

/-- Source: DL 163/2015 [corpo] art. 22 n.º 3 (vigor 2020-11-05). Live alíneas of n.º 3 (leves). -/
def leveAlineas : List String :=
  ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z",
   "aa","bb","cc","dd","ee","ff","gg","hh","ii","jj","kk","ll","mm","nn","oo","pp","qq"]

/-- Source: DL 163/2015 [corpo] art. 22 n.ºs 1-3 (vigor 2020-11-05). Class of the offence in n.º `n`, alínea `al`;
`none` for a revoked or non-existent alínea. -/
def gravity (n : Nat) (al : String) : Option Gravity :=
  match n with
  | 1 => if al ∈ muitoGraveAlineas then some .muitoGrave else none
  | 2 => if al ∈ graveAlineas then some .grave else none
  | 3 => if al ∈ leveAlineas then some .leve else none
  | _ => none

/-- The revoked alínea 2 k) is no offence; the lists carry no duplicate letters. -/
theorem revoked_2k : gravity 2 "k" = none ∧ muitoGraveAlineas.Nodup ∧ graveAlineas.Nodup ∧ leveAlineas.Nodup := by
  decide

/-! ### Alíneas with an operative split -/

/-- Source: DL 163/2015 [corpo] art. 22 n.º 1 l) e n.º 3 a) (vigor 2020-11-05). Breach of the light rules of SERA.3215:
anti-collision lights not shown in flight at night (n.º 1) of a)) is muito grave; any other light rule is leve. -/
def lightsGravity (antiCollisionInFlightAtNight : Bool) : Gravity :=
  if antiCollisionInFlightAtNight then .muitoGrave else .leve

/-- Source: DL 163/2015 [corpo] art. 22 n.º 1 c) e n.º 2 a) (vigor 2020-11-05). Dropping objects or spraying from
aircraft: outside aerial work and emergency jettison it is muito grave (SERA.3115 a)); within them, dropping not in
conformity with the ATS indications is grave (SERA.3115 b)). -/
def droppingGravity (aerialWork emergencyJettison conformsToATS : Bool) : Option Gravity :=
  if !(aerialWork || emergencyJettison) then some .muitoGrave
  else if !conformsToATS then some .grave else none

inductive AirspaceClass | A | B | C | D | E | F | G
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 22 n.º 1 m) e n.º 2 pp) (vigor 2020-11-05). Breach of SERA.6001 / appendix 4
rules: classes A to E muito grave (n.os 1) to 5)), classes F and G grave (n.os 6) and 7)). -/
def airspaceGravity : AirspaceClass → Gravity
  | .F | .G => .grave
  | _ => .muitoGrave

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 v) e n.º 3 d) (vigor 2020-11-05). Acting against an appendix 1 signal:
landing at a place prohibited and marked with signal A1-2 is grave; any other signal misread is leve. -/
def signalGravity (signalA1_2Landing : Bool) : Gravity :=
  if signalA1_2Landing then .grave else .leve

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 s) (vigor 2020-11-05). VFR flight at transonic/supersonic speed
without ANAC authorization, or VFR flight above FL 195 outside the exceptions of SERA.5005 d) 2), is grave. -/
def vfrSpeedLevelOffence (transonicOrSupersonic anacAuthorized : Bool) (flightLevel : Nat)
    (fl195Exception : Bool) : Bool :=
  (transonicOrSupersonic && !anacAuthorized) || (decide (flightLevel > 195) && !fl195Exception)

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 q) (vigor 2020-11-05). VFR take-off/landing at a control-zone aerodrome
or entry in an ATZ / traffic circuit with weather below the SERA.5005 b) minima, unless ATC authorized it: grave. -/
def vfrCtrMinimaOffence (belowMinima atcAuthorized : Bool) : Bool := belowMinima && !atcAuthorized

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 ss) (vigor 2020-11-05). Changing the radiotelephony call-sign type in
flight is grave unless it is temporary, at an ATC unit's request, and in the interest of safety. -/
def callSignChangeOffence (changed temporary atcRequest safetyInterest : Bool) : Bool :=
  changed && !(temporary && atcRequest && safetyInterest)

/-! ### Unmanned free balloons (appendix 2) -/

inductive BalloonClass | light | medium | heavy
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 ff) (vigor 2020-11-05). Grave: heavy balloon operated, without prior
ANSP authorization, at or through a level below 18 000 m pressure-altitude where cloud/obscuration exceeds four oktas
or horizontal visibility is below 8 km (8000 m). -/
def heavyCloudOffence (c : BalloonClass) (levelMetres : Nat) (oktas visibilityMetres : Nat)
    (ansp : Bool) : Bool :=
  c == .heavy && !ansp && decide (levelMetres < 18000) && (decide (oktas > 4) || decide (visibilityMetres < 8000))

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 gg) (vigor 2020-11-05). Grave: launching a medium or heavy balloon so
that it flies below 300 m over densely populated areas or open-air gatherings not associated with the operation. -/
def lowOverPopulatedOffence (c : BalloonClass) (altitudeMetres : Nat) (overPopulated : Bool) : Bool :=
  (c == .medium || c == .heavy) && overPopulated && decide (altitudeMetres < 300)

/-- Source: DL 163/2015 [corpo] art. 22 n.º 3 v) (vigor 2020-11-05). Leve: balloon with a suspended antenna needing a
force above 230 N to break, without coloured pennants at intervals of at most 15 m. `pennantGap = none`: no pennants. -/
def antennaOffence (suspendedAntenna : Bool) (breakingForceN : Nat) (pennantGap : Option Nat) : Bool :=
  suspendedAntenna && decide (breakingForceN > 230) &&
    match pennantGap with
    | none => true
    | some g => decide (g > 15)

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 kk) e n.º 3 w) (vigor 2020-11-05). Pre-flight notification of a medium
or heavy balloon flight (app. 2 n.º 5.1.1): none at all is grave; given less than seven days ahead is leve.
`daysAhead = none`: no notification. -/
def balloonNoticeGravity (c : BalloonClass) (daysAhead : Option Nat) : Option Gravity :=
  if c == .light then none else
  match daysAhead with
  | none => some .grave
  | some d => if d < 7 then some .leve else none

theorem balloonNotice_gradation (c : BalloonClass) (hc : c ≠ .light) (d : Nat) (hd : d < 7) :
    balloonNoticeGravity c none = some .grave ∧ balloonNoticeGravity c (some d) = some .leve := by
  cases c <;> simp_all [balloonNoticeGravity]

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 ll) e n.º 3 aa) (vigor 2020-11-05). Launch notification of a medium or
heavy balloon (n.º 5.2.1): missing is grave, incomplete is leve. -/
def launchNoticeGravity (c : BalloonClass) (notified complete : Bool) : Option Gravity :=
  if c == .light then none
  else if !notified then some .grave
  else if !complete then some .leve else none

/-- Source: DL 163/2015 [corpo] art. 22 n.º 3 y) e z) (vigor 2020-11-05). Changes to the pre-launch information
(n.º 5.1.3): not communicated (y) or communicated less than 6 h before the estimated launch, or, for time-critical
solar/cosmic research, less than 30 min before the planned start (z); both leve. `minutesAhead = none`: not
communicated. -/
def changeNoticeOffence (changed timeCritical : Bool) (minutesAhead : Option Nat) : Bool :=
  changed &&
    match minutesAhead with
    | none => true
    | some m => decide (m < (if timeCritical then 30 else 360))

/-- Source: DL 163/2015 [corpo] art. 22 n.º 3 ee) (vigor 2020-11-05). Leve: the n.º 6.4 information on a heavy balloon
not transmitted to the ATS unit one hour (60 min) before the programmed descent. -/
def descentInfoOffence (c : BalloonClass) (minutesAhead : Option Nat) : Bool :=
  c == .heavy &&
    match minutesAhead with
    | none => true
    | some m => decide (m < 60)

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 mm) e nn) (vigor 2020-11-05). Altitude band of a heavy balloon: n.º 6.1
of app. 2 applies at or below 18 000 m pressure-altitude, n.º 6.2 above it. -/
def inLowBand (altitudeMetres : Nat) : Bool := decide (altitudeMetres ≤ 18000)

/-- The two bands cover every altitude exactly once. -/
theorem altitudeBands_partition (h : Nat) :
    (inLowBand h = true ∧ ¬ h > 18000) ∨ (inLowBand h = false ∧ h > 18000) := by
  by_cases hh : h ≤ 18000 <;> simp [inLowBand, hh] <;> omega

/-- Source: DL 163/2015 [corpo] art. 22 n.º 3 cc) e dd) (vigor 2020-11-05). Maximum interval (minutes) between
position reports of a heavy balloon: 2 h at or below 18 000 m; above, 24 h unless ATS required a shorter interval. -/
def reportInterval (altitudeMetres : Nat) (atsRequired : Option Nat) : Nat :=
  if inLowBand altitudeMetres then 120
  else match atsRequired with
    | some r => if r < 1440 then r else 1440
    | none => 1440

/-- Source: DL 163/2015 [corpo] art. 22 n.º 2 mm) e nn), n.º 3 cc) e dd) (vigor 2020-11-05). Position duties of the
operator of a heavy balloon: not tracking the flight / not giving the reports ATS requires is grave; a gap between
reports longer than `reportInterval` is leve. -/
def positionGravity (tracked atsReportsGiven : Bool) (altitudeMetres : Nat) (atsRequired : Option Nat)
    (gapMinutes : Nat) : Option Gravity :=
  if !(tracked && atsReportsGiven) then some .grave
  else if gapMinutes > reportInterval altitudeMetres atsRequired then some .leve
  else none

/-- Above 18 000 m the interval never exceeds 24 h, and ATS can only shorten it. -/
theorem highInterval_le_day (h : Nat) (r : Option Nat) (hh : h > 18000) :
    reportInterval h r ≤ 1440 := by
  have : inLowBand h = false := by simp [inLowBand]; omega
  unfold reportInterval; rw [this]
  cases r with
  | none => simp
  | some r => by_cases hr : r < 1440 <;> simp [hr] <;> omega

/-! ## Articles 28 and 29 — refusal for unpaid charges -/

/-- Source: DL 163/2015 [corpo] art. 28 (vigor 1900-01-01). Debt ceiling for terminal charges: 10 000 € in cents. -/
def terminalCeiling : Cents := 1000000

/-- Source: DL 163/2015 [corpo] art. 29 (vigor 1900-01-01). Debt ceiling for route charges: 50 000 € in cents. -/
def routeCeiling : Cents := 5000000

/-- Source: DL 163/2015 [corpo] art. 28 (vigor 1900-01-01). Ground to refuse air navigation services: three or more
monthly terminal-charge invoices unpaid on time, or overdue terminal debt plus interest above 10 000 €. -/
def terminalGround (unpaidInvoices : Nat) (debtWithInterest : Cents) : Bool :=
  decide (unpaidInvoices ≥ 3) || decide (debtWithInterest > terminalCeiling)

/-- Source: DL 163/2015 [corpo] art. 29 (vigor 1900-01-01). Refusal for route charges: under a prior agreement with
EUROCONTROL and at its request, when three or more monthly route-charge invoices are unpaid on time or the overdue
route debt plus interest exceeds 50 000 €. -/
def routeGround (priorAgreement eurocontrolRequest : Bool) (unpaidInvoices : Nat) (debtWithInterest : Cents) : Bool :=
  priorAgreement && eurocontrolRequest && (decide (unpaidInvoices ≥ 3) || decide (debtWithInterest > routeCeiling))

/-- Exactly 10 000 € is not enough; one cent more is (strict «superior a»). -/
theorem terminal_cliff : terminalGround 2 1000000 = false ∧ terminalGround 2 1000001 = true := by decide

/-- A debt that triggers art. 29 by amount also exceeds the art. 28 ceiling. -/
theorem route_ceiling_higher (d : Cents) (hd : d > routeCeiling) : d > terminalCeiling := by
  unfold routeCeiling terminalCeiling Cents at *; omega

/-- The art. 28 ground is monotone in the debt. -/
theorem terminalGround_mono (n : Nat) (d d' : Cents) (h : d ≤ d') (hg : terminalGround n d = true) :
    terminalGround n d' = true := by
  unfold terminalGround terminalCeiling Cents at *
  simp only [Bool.or_eq_true, decide_eq_true_eq] at *
  rcases hg with hg | hg
  · exact Or.inl hg
  · exact Or.inr (by omega)

/-! ## Article 30 — notice to the debtor -/

/-- Source: DL 163/2015 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Valid form of the notice: by fax and e-mail or, when
that is not possible, by registered letter with acknowledgement of receipt, addressed to the domicile or seat. -/
def noticeFormOk (faxAndEmail electronicPossible registeredAR toDomicile : Bool) : Bool :=
  toDomicile && (faxAndEmail || (!electronicPossible && registeredAR))

/-- Source: DL 163/2015 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Effective receipt day: the actual receipt when it
was timely; otherwise (late or never) the day the notice would normally have been received. -/
def effectiveReceipt (actual : Option Nat) (normalDay : Nat) : Nat :=
  match actual with
  | some a => if a ≤ normalDay then a else normalDay
  | none => normalDay

/-- Source: DL 163/2015 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Last day to pay: 15 consecutive days counted from
receipt (receipt day excluded). -/
def lastPayDay (receipt : Nat) : Nat := receipt + 15

/-- Source: DL 163/2015 [corpo] arts. 28, 29 e 30 n.ºs 1-3 (vigor 1900-01-01). Services are refused on `day`
(literal reading of n.º 2): a valid notice was sent in a situation of art. 28 or 29, the whole debt was not paid by
the last day, and `day` is after it. `paidOn` is the day the whole debt was paid. -/
def refusedLiteral (ground formOk : Bool) (actual : Option Nat) (normalDay : Nat) (paidOn : Option Nat)
    (day : Nat) : Bool :=
  let last := lastPayDay (effectiveReceipt actual normalDay)
  let paidInTime := match paidOn with | some p => decide (p ≤ last) | none => false
  ground && formOk && !paidInTime && decide (day > last)

/-- Source: DL 163/2015 [corpo] art. 30 n.ºs 1-2 (vigor 1900-01-01). Systematic reading: refusal also requires that
the ground of art. 28/29 still exists at the end of the period. -/
def refusedSystematic (groundAtEnd formOk : Bool) (actual : Option Nat) (normalDay : Nat) (paidOn : Option Nat)
    (day : Nat) : Bool :=
  refusedLiteral groundAtEnd formOk actual normalDay paidOn day

/-- Source: DL 163/2015 [corpo] art. 30 n.º 4 (vigor 1900-01-01). Every notice under n.º 1 is immediately made known to
the relevant aerodrome operators / airport managing entities. -/
def operatorsInformed (noticeSent informed : Bool) : Bool := !noticeSent || informed

/-- Refusal on `day` implies `day ≥ effectiveReceipt + 16`, and by n.º 3 the effective receipt is never later than
the normal receipt day: non-receipt never extends the period. -/
theorem refusal_after_period (g f : Bool) (a : Option Nat) (nd : Nat) (p : Option Nat) (day : Nat)
    (h : refusedLiteral g f a nd p day = true) :
    day ≥ effectiveReceipt a nd + 16 ∧ effectiveReceipt a nd ≤ nd := by
  simp only [refusedLiteral, lastPayDay, Bool.and_eq_true, decide_eq_true_eq] at h
  refine ⟨by omega, ?_⟩
  unfold effectiveReceipt
  cases a with
  | none => simp
  | some x => by_cases hx : x ≤ nd <;> simp [hx] <;> omega

/-- A late-received notice still counts from the normal date (n.º 3): received on day 30, normally on day 10,
unpaid: refused on day 26 already. -/
theorem late_receipt_no_extension :
    refusedLiteral true true (some 30) 10 none 26 = true ∧ refusedLiteral true true (some 30) 10 none 25 = false := by
  decide

/-- Reading point: one invoice, debt 11 000 € notified; 9 000 € paid in time leaves 2 000 € (art. 28 ground gone).
Literally (whole debt unpaid) services are refused; under the systematic reading they are not. -/
theorem partialPayment_literal_refusal :
    let groundAfter := terminalGround 1 200000
    terminalGround 1 1100000 = true ∧ groundAfter = false ∧
    refusedLiteral (terminalGround 1 1100000) true (some 5) 5 none 21 = true ∧
    refusedSystematic groundAfter true (some 5) 5 none 21 = false := by
  decide

end Law.Acts.DL_163_2015.P034
