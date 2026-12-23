import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 108/2018 (proteção contra radiações ionizantes), batch 004

## Articles formalized
Art. 186 (split of the coima: 60 % / 30 % / 10 %), art. 194 (pending processes), art. 195 (licences already issued),
art. 196 (sealed sources: refund of deposits, caducity), art. 197 (installed medical equipment), art. 198 (industrial
sectors with radioactive material), art. 199 (existing exposure situations), art. 205 (regulations), art. 207
(entry into force; n.º 6 of art. 159; qualification criteria meanwhile).

## Modelling choices and readings
* The decreto-lei was published on 2018-12-03 (DR n.º 232/2018, Série I). Art. 207 n.º 1: "entra em vigor 120 dias após
  a sua publicação" is read as the date 120 calendar days after publication (`entryIntoForce`). It
  fixes the day on which the act starts to bind, before art. 189 itself is in force, so it is not
  counted by the CPA nor transferred.
* General rule, art. 189 (vigor 1900-01-01): «Os prazos previstos no presente decreto-lei contam-se
  nos termos previstos no Código do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87, the
  day of the event is not counted (b)), the period is suspended on Saturdays, Sundays and holidays
  (c)) unless it has more than six months (d)), and an end on a day on which the service is closed
  moves to the next working day (f)).
* So the 30 days of arts. 194 n.º 1 and 195 n.º 3 and the 120 days of art. 205 are counted by
  `cpaEnd C false` from the entry into force, whose day is not counted; the last day is inclusive.
* The 12 months of arts. 195 n.º 2, 196 n.º 2, 198 and 199 n.º 2 are consecutive (more than six
  months), and the end is transferred, because the act is done before the authority.
* The five years of art. 195 n.º 5 (to conform to the new regime) and the 24 months of art. 199
  n.º 3 (to carry out the plan) are not periods for an act before a service: the end is not
  transferred and may be a Sunday or a holiday.
* "12 meses" is the same calendar day twelve months later (`addMonths`; the day is clamped to the end of a shorter month).
* Art. 186: percentages are `Rate` in milli-percent. The statute does not say how to round cents; shares are exact
  (`share`, in units of 10^-5 cent) and `shareCents` rounds down; the up to two leftover cents are unassigned
  by the text. The text in the DB prints "10 /prct." for the third share; it is read as 10 %.
* Art. 195 n.º 1 keeps old licences until the end of their original validity "salvaguardando o disposto no n.º 4"; n.º 2
  declares caducous every licence issued up to 2012-12-31. Read as: n.º 2 is the specific exception to n.º 1 (it wins);
  the other reading (n.º 1 only, ignoring n.º 2) is `licenceInForceLiteral` and `readings_differ` gives the exact case.
  Art. 196 n.º 2 repeats art. 195 n.º 2 word for word; it is encoded once (`caducous`) and cited from both.
* Art. 195 n.º 4: after the 30-day deadline of n.º 3 has passed (from the day after it), the holder
  may submit proof himself.
* Art. 197 n.º 1 and 2: "antes de 6 de fevereiro de 2018" is strict; n.º 3: "após" is strict. 1 MeV is "superior" in n.º 1.
  Equipment installed exactly on 2018-02-06 is covered by none of the three numbers (`feb6_in_no_clause`): it is not
  dispensed and n.º 3 does not apply to it; the general requirement elsewhere in the decreto-lei applies. Not a defect
  of the law: a one-day gap in a transitional rule.
* Art. 199 n.º 3: the execution period fixed by the authority "não deve exceder os 24 meses", read as at most 24 months
  from the approval date. Whether activities have an impact that "não possa ser ignorado" is a Bool input.
* Art. 207 n.º 2 and 3: the new qualification criteria of art. 159 n.º 6 apply from 2024-01-01; "até à data" is read as
  strictly before that day, so 2024-01-01 itself is under art. 159 n.º 6.

## Findings
None. (Art. 195 n.º 1 vs n.º 2 and art. 196 n.º 2 repeating art. 195 n.º 2 are drafting points resolved by the
specific-over-general reading above.)

## Left out
Nothing; all nine articles are formalized.
-/

namespace Law.Acts.DL_108_2018.P004

open Law
open Law.Prazos (Cal cpaEnd roll pt)

/-! ## Dates -/

/-- Publication of Decreto-Lei n.º 108/2018 in the Diário da República (série I, n.º 232/2018). -/
def publication : Date := ⟨2018, 12, 3⟩

/-- Same calendar day `n` months later; the day is clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 108/2018 [decreto] art. 207 n.º 1 (vigor 2023-01-01). Entry into force: 120 days after publication. -/
def entryIntoForce : Date := publication.addDays 120

theorem entryIntoForce_date : entryIntoForce = ⟨2019, 4, 2⟩ := by decide +kernel

/-- Source: DL 108/2018 [decreto] art. 189 (vigor 1900-01-01). Deadline "no prazo de 30 dias, a
contar da data da entrada em vigor" (last day, inclusive), in days of the CPA. -/
def thirtyDayDeadline (C : Cal) : Nat := cpaEnd C false entryIntoForce.toDays 30

/-- Source: DL 108/2018 [decreto] art. 189 (vigor 1900-01-01). Deadline "no prazo de 12 meses" after
entry into force (last day, inclusive), moved to the next working day if the service is closed. -/
def twelveMonthDeadline (C : Cal) : Nat := roll C.opn (addMonths entryIntoForce 12).toDays

/-- On the national calendar the 30 days end on 17 May 2019 and the 12 months on 2 April 2020. -/
theorem deadlines_dates :
    thirtyDayDeadline pt = Date.toDays ⟨2019, 5, 17⟩ ∧
      twelveMonthDeadline pt = Date.toDays ⟨2020, 4, 2⟩ := by
  decide +kernel

/-! ## Art. 186: product of the coimas -/

inductive Beneficiary | estado | entidadeQueAplica | apa | ers
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 186 a) (vigor 2024-01-01). Share of the Estado: 60 % (milli-percent). -/
def shareEstado : Rate := 60000

/-- Source: DL 108/2018 [decreto] art. 186 b) (vigor 2024-01-01). Share of the entity applying the coima: 30 %. -/
def shareEntidade : Rate := 30000

/-- Source: DL 108/2018 [decreto] art. 186 c) (vigor 2024-01-01). Share of APA, I. P., or of ERS if the offence concerns practices associated with medical exposures: 10 %. -/
def shareApaOrErs : Rate := 10000

/-- Source: DL 108/2018 [decreto] art. 186 c) (vigor 2024-01-01). The third beneficiary: ERS for medical-exposure offences, otherwise APA, I. P. -/
def thirdBeneficiary (medicalExposureOffence : Bool) : Beneficiary :=
  if medicalExposureOffence then .ers else .apa

/-- Source: DL 108/2018 [decreto] art. 186 (vigor 2024-01-01). Share of a coima (cents) going to a beneficiary, exact, in units of 10^-5 cent. -/
def share (medicalExposureOffence : Bool) (coima : Cents) (b : Beneficiary) : Int :=
  if b = .estado then scaled coima shareEstado
  else if b = .entidadeQueAplica then scaled coima shareEntidade
  else if b = thirdBeneficiary medicalExposureOffence then scaled coima shareApaOrErs
  else 0

/-- Source: DL 108/2018 [decreto] art. 186 (vigor 2024-01-01). The share in whole cents, rounded down (the text does not say how to round). -/
def shareCents (medicalExposureOffence : Bool) (coima : Cents) (b : Beneficiary) : Int :=
  share medicalExposureOffence coima b / 100000

/-- The three shares exhaust the coima exactly (no remainder, no overlap). -/
theorem shares_sum (med : Bool) (c : Cents) :
    share med c .estado + share med c .entidadeQueAplica + share med c (thirdBeneficiary med) = scaled c 100000 := by
  cases med <;> simp [share, thirdBeneficiary, scaled, shareEstado, shareEntidade, shareApaOrErs] <;> omega

/-- Exactly one of APA and ERS gets the third share. -/
theorem apa_ers_exclusive (med : Bool) (c : Cents) :
    share med c .apa = 0 ∨ share med c .ers = 0 := by
  cases med <;> simp [share, thirdBeneficiary]

/-- Rounding down the three shares never gives out more than the coima, and loses at most 2 cents. -/
theorem rounded_shares_bounds (c : Int) :
    c - 2 ≤ shareCents false c .estado + shareCents false c .entidadeQueAplica + shareCents false c .apa ∧
    shareCents false c .estado + shareCents false c .entidadeQueAplica + shareCents false c .apa ≤ c := by
  simp [shareCents, share, thirdBeneficiary, scaled, shareEstado, shareEntidade, shareApaOrErs]
  omega

/-! ## Art. 194: pending processes -/

/-- Source: DL 108/2018 [decreto] art. 194 n.º 1 and art. 189 (vigor 1900-01-01). DGS, IST and
COMRSIN must forward every pending licensing, registo, comunicação prévia or recognition process
(pending on the entry-into-force date) to the competent authority within 30 days of entry into
force, and inform the interested parties. -/
def pendingProcessesForwardedInTime (C : Cal) (forwardedOn : Date)
    (interestedPartiesInformed : Bool) : Bool :=
  decide (forwardedOn.toDays ≤ thirtyDayDeadline C) && interestedPartiesInformed

/-- A process pending on the entry-into-force date. -/
def isPending (openedOn : Date) (concludedOn : Option Date) : Bool :=
  decide (openedOn < entryIntoForce) && (match concludedOn with | none => true | some d => decide (entryIntoForce ≤ d))

/-- Source: DL 108/2018 [decreto] art. 194 n.º 2 (vigor 1900-01-01). The authority continues the process, reuses the acts already done and decides under this decreto-lei. -/
def pendingProcessContinuedProperly (reusesPriorActs decidesUnderNewRegime : Bool) : Bool :=
  reusesPriorActs && decidesUnderNewRegime

/-- A process opened on the entry-into-force day itself is not "pending at that date" in the sense of n.º 1 (it is a new process). -/
theorem opened_on_entry_not_pending : isPending entryIntoForce none = false := by decide

/-! ## Arts. 195 and 196: licences already issued -/

/-- Source: DL 108/2018 [decreto] art. 195 n.º 2 (vigor 1900-01-01). Licences or authorisations issued up to 2012-12-31 are caducous on the entry-into-force date. -/
def caducous (issuedOn : Date) : Bool := decide (issuedOn ≤ ⟨2012, 12, 31⟩)

/-- Source: DL 108/2018 [decreto] art. 196 n.º 2 (vigor 1900-01-01). Word for word the same rule as art. 195 n.º 2: licences or authorisations issued up to 2012-12-31 are caducous at entry into force. -/
def caducousArt196 (issuedOn : Date) : Bool := caducous issuedOn

/-- Source: DL 108/2018 [decreto] art. 195 n.º 2 and art. 189 (vigor 1900-01-01). The holder of a
caducous licence who wants to go on must regularise within 12 months of entry into force. -/
def regularisationInTime (C : Cal) (regularisedOn : Date) : Bool :=
  decide (regularisedOn.toDays ≤ twelveMonthDeadline C)

/-- Source: DL 108/2018 [decreto] art. 195 n.º 1 and 2 (vigor 1900-01-01). A licence issued before entry into force is in force on `on` (not earlier than entry into force) until its original expiry, unless caducous under n.º 2 (specific rule wins). -/
def licenceInForce (issuedOn originalExpiry on : Date) : Bool :=
  decide (issuedOn < entryIntoForce) && decide (entryIntoForce ≤ on) && decide (on ≤ originalExpiry) && !caducous issuedOn

/-- The literal reading of n.º 1 alone (n.º 2 ignored). -/
def licenceInForceLiteral (issuedOn originalExpiry on : Date) : Bool :=
  decide (issuedOn < entryIntoForce) && decide (entryIntoForce ≤ on) && decide (on ≤ originalExpiry)

/-- The two readings differ exactly for licences issued up to 2012-12-31 and still unexpired at `on`. -/
theorem readings_differ :
    licenceInForce ⟨2010, 5, 1⟩ ⟨2030, 1, 1⟩ ⟨2019, 6, 1⟩ = false ∧
    licenceInForceLiteral ⟨2010, 5, 1⟩ ⟨2030, 1, 1⟩ ⟨2019, 6, 1⟩ = true := by decide

/-- Licences issued from 2013-01-01 on are unaffected by n.º 2: both readings agree. -/
theorem readings_agree_after_2012 (i e o : Date) (h : ¬ i ≤ ⟨2012, 12, 31⟩) :
    licenceInForce i e o = licenceInForceLiteral i e o := by
  have : caducous i = false := by simp [caducous, h]
  simp [licenceInForce, licenceInForceLiteral, this]

/-- Art. 196 n.º 2 and art. 195 n.º 2 are the same rule. -/
theorem art196_n2_eq_art195_n2 (d : Date) : caducousArt196 d = caducous d := rfl

/-- Source: DL 108/2018 [decreto] art. 195 n.º 3 and art. 189 (vigor 1900-01-01). DGS, IST and
COMRSIN send, electronically, copies of licences they issued that remain in force, within 30 days of
entry into force. -/
def copiesSentInTime (C : Cal) (sentOn : Date) (electronically : Bool) : Bool :=
  decide (sentOn.toDays ≤ thirtyDayDeadline C) && electronically

/-- Source: DL 108/2018 [decreto] art. 195 n.º 4 and art. 189 (vigor 1900-01-01). Once the 30-day
period of n.º 3 has ended without the entities having sent proof, holders may submit proof of issue
electronically. -/
def holderMaySubmitProof (C : Cal) (today : Date) (entitySentProof : Bool) : Bool :=
  decide (thirtyDayDeadline C < today.toDays) && !entitySentProof

/-- Holders cannot submit their own proof on or before the last day of the entities' period. -/
theorem holder_proof_not_before_deadline (C : Cal) (d : Date) (s : Bool)
    (h : d.toDays ≤ thirtyDayDeadline C) : holderMaySubmitProof C d s = false := by
  have : ¬ thirtyDayDeadline C < d.toDays := Nat.not_lt.mpr h
  simp [holderMaySubmitProof, this]

/-- Source: DL 108/2018 [decreto] art. 195 n.º 5 (vigor 1900-01-01). Every holder of a pre-existing licence must comply with the new regime within 5 years of entry into force, and whenever renewal is requested. -/
def mustConformBy (renewalRequestedOn : Option Date) : Date :=
  match renewalRequestedOn with
  | none => addMonths entryIntoForce 60
  | some r => if r < addMonths entryIntoForce 60 then r else addMonths entryIntoForce 60

/-- Conformity is never due later than 5 years after entry into force. -/
theorem conform_at_most_5_years (r : Option Date) : mustConformBy r ≤ addMonths entryIntoForce 60 := by
  cases r with
  | none => exact Nat.le_refl _
  | some r =>
    simp only [mustConformBy]
    split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-- Source: DL 108/2018 [decreto] art. 196 n.º 1 (vigor 1900-01-01). IST must refund the deposit (caução) of a sealed radioactive source proven to have been returned to the original supplier between 2015-01-30 and the entry into force (both ends inclusive). -/
def depositRefundable (returnedToSupplierOn : Date) (returnProven : Bool) : Bool :=
  returnProven && decide ((⟨2015, 1, 30⟩ : Date) ≤ returnedToSupplierOn) && decide (returnedToSupplierOn ≤ entryIntoForce)

/-! ## Art. 197: medical equipment already installed -/

inductive EquipmentKind | externalBeamRadiotherapy | interventionalRadiology | computedTomography | other
  deriving DecidableEq, Repr

/-- The date "6 de fevereiro de 2018" in art. 197. -/
def cutoff197 : Date := ⟨2018, 2, 6⟩

/-- Source: DL 108/2018 [decreto] art. 197 n.º 1 (vigor 1900-01-01). External-beam radiotherapy equipment above 1 MeV (1000 keV, strict) installed before 2018-02-06 is dispensed from having a device to verify the basic therapeutic parameters. -/
def dispensedTherapeuticVerification (k : EquipmentKind) (nominalEnergyKeV : Nat) (installedOn : Date) : Bool :=
  decide (k = .externalBeamRadiotherapy) && decide (1000 < nominalEnergyKeV) && decide (installedOn < cutoff197)

/-- Source: DL 108/2018 [decreto] art. 197 n.º 2 (vigor 1900-01-01). Interventional radiology equipment installed before 2018-02-06 is dispensed from having a device or function informing the person responsible for the exposure of the radiation produced during the procedure. -/
def dispensedRadiationInfoDevice (k : EquipmentKind) (installedOn : Date) : Bool :=
  decide (k = .interventionalRadiology) && decide (installedOn < cutoff197)

/-- Source: DL 108/2018 [decreto] art. 197 n.º 3 (vigor 1900-01-01). Interventional radiology or CT equipment installed after 2018-02-06 must be able to transfer the information required by art. 105 n.º 6 into the examination report. -/
def mustTransferInfoToReport (k : EquipmentKind) (installedOn : Date) : Bool :=
  (decide (k = .interventionalRadiology) || decide (k = .computedTomography)) && decide (cutoff197 < installedOn)

/-- Equipment installed on 2018-02-06 itself is in none of the three clauses. -/
theorem feb6_in_no_clause (k : EquipmentKind) (e : Nat) :
    dispensedTherapeuticVerification k e cutoff197 = false ∧ dispensedRadiationInfoDevice k cutoff197 = false ∧
    mustTransferInfoToReport k cutoff197 = false := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [dispensedTherapeuticVerification, dispensedRadiationInfoDevice, mustTransferInfoToReport,
    show ¬ cutoff197 < cutoff197 from by decide]

/-- Interventional radiology installed on any other date is either dispensed (n.º 2) or obliged (n.º 3), never both. -/
theorem ir_dispensed_xor_obliged (d : Date) :
    ¬ (dispensedRadiationInfoDevice .interventionalRadiology d = true ∧ mustTransferInfoToReport .interventionalRadiology d = true) := by
  intro ⟨h1, h2⟩
  simp only [dispensedRadiationInfoDevice, mustTransferInfoToReport] at h1 h2
  simp at h1 h2
  exact Nat.lt_asymm h1 h2

/-! ## Art. 198 and 199 -/

/-- Source: DL 108/2018 [decreto] art. 198 and art. 189 (vigor 1900-01-01). Entities covered by art.
60 must present the radiological safety assessment of art. 61 to the competent authority within 12
months of entry into force. -/
def safetyAssessmentInTime (C : Cal) (coveredByArt60 : Bool) (presentedOn : Date) : Bool :=
  !coveredByArt60 || decide (presentedOn.toDays ≤ twelveMonthDeadline C)

/-- Source: DL 108/2018 [decreto] art. 199 n.º 1 (vigor 1900-01-01). An operator already carrying out, at entry into force, an art. 60 activity (or another whose impact cannot be ignored) must carry out the radiological characterisation of the area. -/
def mustCharacterise (activeAtEntry : Bool) (art60Activity impactNotIgnorable : Bool) : Bool :=
  activeAtEntry && (art60Activity || impactNotIgnorable)

/-- Source: DL 108/2018 [decreto] art. 199 n.º 2 and art. 189 (vigor 1900-01-01). Characterisation
plans must be submitted within 12 months of entry into force. -/
def planSubmittedInTime (C : Cal) (submittedOn : Date) : Bool :=
  decide (submittedOn.toDays ≤ twelveMonthDeadline C)

/-- Source: DL 108/2018 [decreto] art. 199 n.º 3 (vigor 1900-01-01). The authority approves the plans and fixes the execution period, which should not exceed 24 months (months counted from approval). -/
def executionPeriodAcceptable (approvedOn executionEnd : Date) : Bool :=
  decide (executionEnd ≤ addMonths approvedOn 24)

/-- Source: DL 108/2018 [decreto] art. 199 n.º 4 (vigor 1900-01-01). After assessing the results the authority decides whether the activity is an existing-exposure situation (a judgment, input). -/
def isExistingExposureSituation (authorityDecides : Bool) : Bool := authorityDecides

/-! ## Art. 205 and 207 -/

/-- Source: DL 108/2018 [decreto] art. 205 and art. 189 (vigor 1900-01-01). The regulations foreseen
are to be approved within 120 days of entry into force: last day. -/
def regulationDeadline (C : Cal) : Nat := cpaEnd C false entryIntoForce.toDays 120

/-- On the national calendar the 120 days end on 25 September 2019. -/
theorem regulationDeadline_date : regulationDeadline pt = Date.toDays ⟨2019, 9, 25⟩ := by
  decide +kernel

/-- Source: DL 108/2018 [decreto] art. 205 and art. 189 (vigor 1900-01-01). Regulation approved in
time. -/
def regulationInTime (C : Cal) (approvedOn : Date) : Bool :=
  decide (approvedOn.toDays ≤ regulationDeadline C)

/-- Source: DL 108/2018 [decreto] art. 207 n.º 1 (vigor 2023-01-01). The decreto-lei is in force on `d` iff `d` is not before the entry-into-force date. -/
def inForce (d : Date) : Bool := decide (entryIntoForce ≤ d)

/-- Source: DL 108/2018 [decreto] art. 207 n.º 2 (vigor 2023-01-01). Art. 159 n.º 6 produces effects from 2024-01-01. -/
def art159n6EffectDate : Date := ⟨2024, 1, 1⟩

inductive QualificationCriteria | setByAuthority | art159n6
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 207 n.º 2 and 3 (vigor 2023-01-01). Who determines the qualification criteria of the radiation-protection officer on a date: the authority before 2024-01-01, art. 159 n.º 6 from that day. -/
def criteriaOn (d : Date) : QualificationCriteria :=
  if d < art159n6EffectDate then .setByAuthority else .art159n6

/-- On and after 2024-01-01 the criteria are those of art. 159 n.º 6 (the two regimes neither overlap nor leave a gap). -/
theorem criteria_from_2024 (d : Date) (h : art159n6EffectDate ≤ d) : criteriaOn d = .art159n6 := by
  have : ¬ d < art159n6EffectDate := Nat.not_lt.mpr h
  simp [criteriaOn, this]

/-- The regime in force during the five years' gap between entry into force and 2024: the authority's. -/
theorem criteria_at_entry : criteriaOn entryIntoForce = .setByAuthority := by decide

end Law.Acts.DL_108_2018.P004
