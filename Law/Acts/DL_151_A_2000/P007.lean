import Law.Common

/-!
# DL 151-A/2000 (licenciamento de redes e estações de radiocomunicações), batch 007

## Articles formalized
* 2.º (definições): n.º 1 e) the 3000 GHz upper bound of radio waves and the "sem guia artificial" condition,
  g) optical radiation as the band between that bound and the X-ray limit; n.º 2 (residual reference to the ITU
  Radio Regulations) is recorded in the header only.
* 13.º (licenças temporárias): at most 180 days, one renewal of equal or shorter length; application at least
  10 days before the intended start, unless the ICP dispenses it in exceptional cases.
* 14.º (transmissibilidade): transferable licences except temporary ones; prior communication; 45-day period for
  the ICP-ANACOM to pronounce (oppose or impose conditions); a network licence carries its station licences; the
  term is not suspended nor interrupted by the transfer.
* 15.º (validade e renovação): 5-year validity (or a different period under n.º 2), automatic renewal unless a
  written reasoned ICP communication or a holder's non-renewal notice is made at least 60 days before the end.
* 17.º (revogação): non-payment of the art. 19 n.º 1 fees for two consecutive years plus failure to pay within
  10 days of notice, or holder's request; two-year bar on a new licence after a non-payment revocation; no refund.
* 19.º (taxas): fee with the temporary-licence reduction (n.º 3), the urgency fee when the ICP dispensed the
  10-day period (n.º 4), the civil-protection / fire reductions (n.º 5), the SIRESP and VTS exemptions (n.º 11-12),
  and the 15 % surcharge for payment more than 90 days late (n.º 8). Amounts and reduction percentages are fixed
  by portaria (n.º 7): parameters.
* 25.º (contra-ordenações): the offences a)-l), the two coima frames (n.º 2, n.º 3) by type of agent, the
  accessory sanctions (licence suspension up to two years, forfeiture of stations after 60 days), and the
  punishability of attempt and negligence.
* 27.º: n.º 3 split of coima proceeds, 60 % State / 40 % ICP (n.º 1, 2, 4: competence and publicity, not
  decidable; covered here by the article citation).

## Modelling choices and readings
* Days are plain day numbers (`Nat`); a period of `k` days from day `s` ends on `s + k`. "Até 60 dias antes do
  termo" is read as `day + 60 ≤ end`; "antecedência mínima de 10 dias" as `request + 10 ≤ start`.
* 13 n.º 1 "renovadas uma vez por período de duração igual ou inferior": renewal ≤ the initial period.
* 15 n.º 3-4: a holder's non-renewal notice sent later than 60 days before the end is not addressed by the text.
  `renewsStrict` treats it as ineffective (n.º 4 presumes renewal unless the n.º 3 communication was made),
  `renewsLenient` gives it effect anyway; `late_optout_readings_differ` shows the two differ exactly there. Noted,
  not claimed as a finding.
* 17 n.º 2: "dois anos a contar da data da decisão" is the same calendar day two years later (`Date` with
  `y + 2`; a 29 February decision is not specially handled).
* 19: amounts in cents, reductions in milli-percent (`Rate`), exact results in 10⁻⁵ cent (`Law.scaled`) because
  the statute does not round. Interest at the legal rate (n.º 8) is an input.
* 25: whether a fact fits an alínea, and whether the agent is a pessoa singular or colectiva, are inputs.

## Findings
None.

## Notes (not findings)
* `frames_n2_below_n3`: every bound of the n.º 2 frame (a), b), g)) is below the n.º 3 frame, so using the spectrum
  without authorisation (b)) is punished more lightly than using an unlicensed station (d)); a policy choice.
* 14: n.º 2 asks only for prior communication and n.º 6 gives the ICP 45 days to oppose, with no stated waiting
  period before the transfer may take effect; 25 n.º 1 h) punishes only transfer without communication or
  breach of imposed conditions. Left as a note: the effect of a later opposition is a matter of administrative
  law outside the text.
* 25 n.º 2-3: the odd amounts 3740,98 / 44 891,81 are as in the DB text.
* 15 n.º 1 applies to licences in general; temporary licences have their own cap in 13 n.º 1 (lex specialis).

## Left out
* 2 n.º 1 a)-d), f), h)-j), n.º 2: classificatory definitions with no decidable threshold.
* 19 n.º 2 (criteria for setting the amounts), 6, 9, 13 (auction regulations, revenue allocation).
-/

namespace Law.Acts.DL_151_A_2000.P007

open Law

/-! ## Art. 2 — radio waves and optical radiation -/

/-- Source: DL 151-A/2000 [corpo] art. 2 n.º 1 e) (vigor 2009-10-03). Upper frequency bound of radio waves,
3000 GHz, in Hz. -/
def radioUpperHz : Nat := 3000 * 1000000000

/-- Source: DL 151-A/2000 [corpo] art. 2 n.º 1 e) (vigor 2009-10-03). A radio wave: electromagnetic wave below
3000 GHz propagating in space without an artificial guide. -/
def isRadioWave (freqHz : Nat) (artificialGuide : Bool) : Bool :=
  decide (freqHz < radioUpperHz) && !artificialGuide

/-- Source: DL 151-A/2000 [corpo] art. 2 n.º 1 g) (vigor 2009-10-03). Optical radiation: between the upper limit
of radio waves and the X-ray limit (here as frequencies; `xRayHz` is outside the text). -/
def isOptical (xRayHz freqHz : Nat) : Bool :=
  decide (radioUpperHz ≤ freqHz) && decide (freqHz < xRayHz)

/-- Radio waves and optical radiation never overlap in frequency. -/
theorem radio_optical_disjoint (x f : Nat) (g : Bool) :
    ¬ (isRadioWave f g = true ∧ isOptical x f = true) := by
  simp [isRadioWave, isOptical]
  omega

/-- No gap: every unguided wave below the X-ray limit is a radio wave or optical radiation. -/
theorem radio_optical_cover (x f : Nat) (h : f < x) :
    isRadioWave f false = true ∨ isOptical x f = true := by
  simp [isRadioWave, isOptical]
  omega

/-! ## Art. 13 — temporary licences -/

/-- Source: DL 151-A/2000 [corpo] art. 13 n.º 1 (vigor 2009-10-03). Maximum initial period of a temporary
licence, in days. -/
def tempMaxDays : Nat := 180

/-- Source: DL 151-A/2000 [corpo] art. 13 n.º 1 (vigor 2009-10-03). A temporary licence of `initial` days with an
optional single renewal of equal or shorter length. -/
def tempLicenceValid (initial : Nat) (renewal : Option Nat) : Bool :=
  decide (initial ≤ tempMaxDays) &&
    match renewal with
    | none => true
    | some r => decide (r ≤ initial)

/-- Total duration of a temporary licence including its renewal. -/
def tempTotal (initial : Nat) (renewal : Option Nat) : Nat := initial + renewal.getD 0

/-- A temporary licence can never last more than 360 days in total. -/
theorem temp_total_le_360 (i : Nat) (r : Option Nat) (h : tempLicenceValid i r = true) :
    tempTotal i r ≤ 360 := by
  cases r <;> simp_all [tempLicenceValid, tempTotal, tempMaxDays] <;> omega

/-- Source: DL 151-A/2000 [corpo] art. 13 n.º 2 (vigor 2009-10-03). Minimum advance notice of a temporary
licence application, in days. -/
def tempNoticeDays : Nat := 10

/-- Source: DL 151-A/2000 [corpo] art. 13 n.º 2 (vigor 2009-10-03). The application is timely when filed at least
10 days before the intended start. -/
def tempApplicationTimely (requestDay startDay : Nat) : Bool :=
  decide (requestDay + tempNoticeDays ≤ startDay)

/-- Source: DL 151-A/2000 [corpo] art. 13 n.º 3 (vigor 2009-10-03). The application is admissible when timely
or when the ICP dispenses the period in an exceptional case (`icpDispenses`, judgment of the ICP). -/
def tempApplicationAdmissible (requestDay startDay : Nat) (icpDispenses : Bool) : Bool :=
  tempApplicationTimely requestDay startDay || icpDispenses

/-! ## Art. 14 — transfer of licences -/

/-- A licence: holder, kind, end of the current term, and (for a network) its station licences. -/
structure Licence where
  holder : Nat
  temporary : Bool
  network : Bool
  endDay : Nat
  stationHolders : List Nat
  deriving Repr, DecidableEq

/-- Source: DL 151-A/2000 [corpo] art. 14 n.º 1, n.º 5 (vigor 2009-10-03). Network and station licences are
transferable, temporary licences (art. 13) are not. -/
def transferable (l : Licence) : Bool := !l.temporary

/-- Source: DL 151-A/2000 [corpo] art. 14 n.º 6 (vigor 2009-10-03). Maximum period for the ICP-ANACOM to pronounce
on the transfer communication, in days. -/
def icpPronounceDays : Nat := 45

/-- Source: DL 151-A/2000 [corpo] art. 14 n.º 6 (vigor 2009-10-03). The ICP-ANACOM pronouncement is within time. -/
def icpPronouncementTimely (communicationDay pronouncementDay : Nat) : Bool :=
  decide (pronouncementDay ≤ communicationDay + icpPronounceDays)

/-- Source: DL 151-A/2000 [corpo] art. 14 n.º 2, n.º 5, n.º 6 (vigor 2009-10-03). A transfer is lawful when the
licence is transferable, the holder communicated it beforehand, the ICP did not oppose, and the conditions it
imposed (if any) are met. -/
def transferLawful (l : Licence) (communicatedBefore icpOpposed conditionsMet : Bool) : Bool :=
  transferable l && communicatedBefore && !icpOpposed && conditionsMet

/-- Source: DL 151-A/2000 [corpo] art. 14 n.º 3, n.º 4, n.º 7 (vigor 2009-10-03). Effect of the transfer: the
transferee takes the licence with all its rights and obligations, a network licence carries its station licences,
and the term (`endDay`) runs on unchanged. -/
def transfer (l : Licence) (newHolder : Nat) : Licence :=
  { l with holder := newHolder,
           stationHolders := if l.network then l.stationHolders.map (fun _ => newHolder) else l.stationHolders }

/-- After transferring a network licence, every station licence belongs to the transferee. -/
theorem network_transfer_moves_stations (l : Licence) (n : Nat) (h : l.network = true) :
    ∀ s ∈ (transfer l n).stationHolders, s = n := by
  intro s hs
  simp [transfer, h] at hs
  obtain ⟨_, _, rfl⟩ := hs
  rfl

/-! ## Art. 15 — validity and renewal -/

/-- Source: DL 151-A/2000 [corpo] art. 15 n.º 1, n.º 2 (vigor 2009-10-03). Validity in years: 5, unless the
ICP-ANACOM fixes another period (frequency-use right or justified reason). -/
def validityYears (icpPeriod : Option Nat) : Nat := icpPeriod.getD 5

/-- Source: DL 151-A/2000 [corpo] art. 15 n.º 1, n.º 3 (vigor 2009-10-03). Minimum notice, in days before the end
of validity, for the ICP's objection or the holder's non-renewal notice. -/
def renewalNoticeDays : Nat := 60

/-- A communication made on `day` is timely for a term ending on `endDay`. -/
def noticeTimely (endDay day : Nat) : Bool := decide (day + renewalNoticeDays ≤ endDay)

/-- Source: DL 151-A/2000 [corpo] art. 15 n.º 1 (vigor 2009-10-03). The ICP's objection to renewal is effective if
written, duly reasoned and made at least 60 days before the end. -/
def icpObjectionEffective (endDay : Nat) (objection : Option Nat) (writtenReasoned : Bool) : Bool :=
  match objection with
  | none => false
  | some d => writtenReasoned && noticeTimely endDay d

/-- Source: DL 151-A/2000 [corpo] art. 15 n.º 1, n.º 3, n.º 4 (vigor 2009-10-03). Automatic renewal, strict
reading: only a holder's notice made at least 60 days before the end prevents renewal; otherwise the ICP presumes
interest in renewal. -/
def renewsStrict (endDay : Nat) (objection : Option Nat) (writtenReasoned : Bool) (holderNotice : Option Nat) :
    Bool :=
  !icpObjectionEffective endDay objection writtenReasoned &&
    match holderNotice with
    | none => true
    | some d => !noticeTimely endDay d

/-- Source: DL 151-A/2000 [corpo] art. 15 n.º 3, n.º 4 (vigor 2009-10-03). Lenient reading: any holder's
non-renewal notice before the end, even late, prevents renewal (n.º 4 speaks of the "ausência" of the
communication). -/
def renewsLenient (endDay : Nat) (objection : Option Nat) (writtenReasoned : Bool) (holderNotice : Option Nat) :
    Bool :=
  !icpObjectionEffective endDay objection writtenReasoned && holderNotice.isNone

/-- The two readings of 15 n.º 3-4 differ exactly when the holder's notice is late. -/
theorem late_optout_readings_differ (e d : Nat) (o : Option Nat) (w : Bool) :
    renewsStrict e o w (some d) ≠ renewsLenient e o w (some d) ↔
      (icpObjectionEffective e o w = false ∧ noticeTimely e d = false) := by
  cases h1 : icpObjectionEffective e o w <;> cases h2 : noticeTimely e d <;>
    simp [renewsStrict, renewsLenient, h1, h2]

/-! ## Art. 17 — revocation -/

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 1 a) (vigor 2009-10-03). Period, in days after notice, to pay the
overdue fees before revocation. -/
def payAfterNoticeDays : Nat := 10

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 1 a) (vigor 2009-10-03). Ground a): art. 19 n.º 1 fees unpaid for
two consecutive years and not paid within 10 days of a proper notice. -/
def revocableForNonPayment (consecutiveUnpaidYears : Nat) (notifiedDay : Option Nat) (paidDay : Option Nat) :
    Bool :=
  decide (2 ≤ consecutiveUnpaidYears) &&
    match notifiedDay with
    | none => false
    | some n =>
      match paidDay with
      | none => true
      | some p => decide (n + payAfterNoticeDays < p)

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 1 (vigor 2009-10-03). The licence may be revoked on ground a) or at
the holder's request (b). -/
def revocable (consecutiveUnpaidYears : Nat) (notifiedDay paidDay : Option Nat) (holderRequest : Bool) : Bool :=
  revocableForNonPayment consecutiveUnpaidYears notifiedDay paidDay || holderRequest

/-- Without a notice to pay, non-payment alone never allows revocation. -/
theorem no_revocation_without_notice (y : Nat) (p : Option Nat) :
    revocableForNonPayment y none p = false := by
  simp [revocableForNonPayment]

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 2 (vigor 2009-10-03). End of the two-year bar on a new licence,
counted from the revocation decision. -/
def newLicenceBarEnd (decision : Date) : Date := ⟨decision.y + 2, decision.m, decision.d⟩

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 2 (vigor 2009-10-03). A new licence may be granted to the former
holder unless the revocation was for non-payment (ground a)) and two years from the decision have not elapsed. -/
def newLicenceGrantable (revokedForNonPayment : Bool) (decision request : Date) : Bool :=
  !(revokedForNonPayment && decide (request < newLicenceBarEnd decision))

/-- Source: DL 151-A/2000 [corpo] art. 17 n.º 3 (vigor 2009-10-03). Fees already paid are not refunded on
revocation. -/
def refundOnRevocation (_paid : Cents) : Cents := 0

/-! ## Art. 19 — fees -/

/-- Source: DL 151-A/2000 [corpo] art. 19 n.º 11, n.º 12 (vigor 2015-01-01). Exempt uses: the SIRESP network
entities and the VTS (ANCTM and its supporting entity). -/
inductive Exemption
  | none
  | siresp
  | vts
  deriving DecidableEq, Repr

/-- Inputs of the spectrum-use fee. Amounts and percentages come from the portaria (n.º 7). -/
structure FeeCase where
  base : Cents            -- n.º 1 amount fixed by portaria
  temporary : Bool        -- n.º 3
  tempReduction : Rate    -- n.º 3 percentage (portaria)
  icpDispensed : Bool     -- n.º 4: art. 13 n.º 3 dispensation used
  urgencyFee : Cents      -- n.º 4 amount (portaria)
  protectionReduction : Option Rate  -- n.º 5 a)/b) entity and its percentage (portaria)
  exemption : Exemption   -- n.º 11, n.º 12

/-- Source: DL 151-A/2000 [corpo] art. 19 n.º 1, n.º 3, n.º 4, n.º 5, n.º 11, n.º 12 (vigor 2015-01-01). Fee due,
in 10⁻⁵ cent: base minus the temporary and civil-protection reductions, plus the urgency fee when the ICP
dispensed the 10-day period; zero for SIRESP / VTS. -/
def feeDue (c : FeeCase) : Int :=
  if c.exemption ≠ .none then 0 else
    let full := scaled c.base 100000
    let afterTemp := if c.temporary then full - scaled c.base c.tempReduction else full
    let afterProt := match c.protectionReduction with
      | none => afterTemp
      | some r => afterTemp - afterTemp * r / 100000
    afterProt + (if c.icpDispensed then scaled c.urgencyFee 100000 else 0)

/-- Source: DL 151-A/2000 [corpo] art. 19 n.º 8 (vigor 2015-01-01). Delay, in days, beyond which the surcharge
applies. -/
def surchargeAfterDays : Nat := 90

/-- Source: DL 151-A/2000 [corpo] art. 19 n.º 8 (vigor 2015-01-01). Surcharge rate, 15 % (milli-percent). -/
def surchargeRate : Rate := 15000

/-- Source: DL 151-A/2000 [corpo] art. 19 n.º 8 (vigor 2015-01-01). Late-payment charge, in 10⁻⁵ cent: legal-rate
interest (input, already in 10⁻⁵ cent) plus a 15 % surcharge on the fee when the delay exceeds 90 days. -/
def lateCharge (fee : Cents) (delayDays : Nat) (interest : Int) : Int :=
  interest + (if surchargeAfterDays < delayDays then scaled fee surchargeRate else 0)

/-- Cliff: one more day of delay (day 90 → 91) adds 15 % of the fee at once. -/
theorem surcharge_cliff (fee : Cents) (i : Int) :
    lateCharge fee 91 i - lateCharge fee 90 i = fee * 15000 := by
  simp [lateCharge, surchargeAfterDays, surchargeRate, scaled]
  omega

/-- The SIRESP / VTS exemptions override everything else, including the urgency fee. -/
theorem exempt_pays_nothing (c : FeeCase) (h : c.exemption ≠ .none) : feeDue c = 0 := by
  simp [feeDue, h]

/-! ## Art. 25 — contra-ordenações -/

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 1 (vigor 2009-10-03). The offences of n.º 1 (i) and k) revoked). -/
inductive Offence
  | a | b | c | d | e | f | g | h | j | l
  deriving DecidableEq, Repr

inductive Agent
  | singular
  | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 2 (vigor 2009-10-03). The lighter frame applies to a), b), g). -/
def lighterFrame : Offence → Bool
  | .a | .b | .g => true
  | _ => false

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 2, n.º 3 (vigor 2009-10-03). Coima frame (min, max) in cents. -/
def coimaFrame (o : Offence) (ag : Agent) : Cents × Cents :=
  if lighterFrame o then
    match ag with
    | .singular => (10000, 250000)
    | .colectiva => (15000, 500000)
  else
    match ag with
    | .singular => (25000, 374098)
    | .colectiva => (50000, 4489181)

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 2, n.º 3, n.º 6 (vigor 2009-10-03). A coima is within the frame;
attempt and negligence are punishable within the same frame (no reduction stated). -/
def coimaLawful (o : Offence) (ag : Agent) (amount : Cents) : Bool :=
  decide ((coimaFrame o ag).1 ≤ amount) && decide (amount ≤ (coimaFrame o ag).2)

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 4 (vigor 2009-10-03). Licence suspension (up to two years) is
available only for e) and f). -/
def suspensionAvailable (o : Offence) (years : Nat) : Bool :=
  (o == .e || o == .f) && decide (years ≤ 2)

/-- Source: DL 151-A/2000 [corpo] art. 25 n.º 5 (vigor 2009-10-03). Forfeiture of the stations to the State, for
b), c), d), f), h), j), when return of the sealed / dismantled stations is not requested within 60 days of receipt
of the decision. -/
def forfeitureAvailable (o : Offence) (receiptDay : Nat) (returnRequested : Option Nat) : Bool :=
  (match o with
   | .b | .c | .d | .f | .h | .j => true
   | _ => false) &&
  match returnRequested with
  | none => true
  | some r => decide (receiptDay + 60 < r)

/-- Every frame is well formed (min ≤ max). -/
theorem frames_well_formed : ∀ o ag, (coimaFrame o ag).1 ≤ (coimaFrame o ag).2 := by
  intro o ag; cases o <;> cases ag <;> decide

/-- The n.º 2 frame lies entirely below the n.º 3 frame, for both kinds of agent. -/
theorem frames_n2_below_n3 (o o' : Offence) (ag : Agent) (h : lighterFrame o = true)
    (h' : lighterFrame o' = false) :
    (coimaFrame o ag).1 < (coimaFrame o' ag).1 ∧ (coimaFrame o ag).2 < (coimaFrame o' ag).2 := by
  cases ag <;> simp [coimaFrame, h, h'] <;> decide

/-- The licence-suspension sanction never applies to the lighter-frame offences. -/
theorem no_suspension_for_lighter (o : Offence) (y : Nat) (h : lighterFrame o = true) :
    suspensionAvailable o y = false := by
  cases o <;> simp_all [lighterFrame, suspensionAvailable]

/-! ## Art. 27 — destination of coima proceeds -/

/-- Source: DL 151-A/2000 [corpo] art. 27 n.º 3 (vigor 1900-01-01). State's share, 60 % (rounded down to the cent;
the statute does not round). -/
def stateShare (coima : Cents) : Cents := coima * 60 / 100

/-- Source: DL 151-A/2000 [corpo] art. 27 n.º 3 (vigor 1900-01-01). ICP's share, 40 % (the remainder). -/
def icpShare (coima : Cents) : Cents := coima - stateShare coima

/-- The two shares exhaust the coima, and from 4 cents on (every coima of art. 25 is far above) the State never
receives less than the ICP despite rounding down. -/
theorem shares_sum (x : Cents) (h : 4 ≤ x) :
    stateShare x + icpShare x = x ∧ icpShare x ≤ stateShare x := by
  unfold icpShare stateShare Cents at *
  omega

end Law.Acts.DL_151_A_2000.P007
