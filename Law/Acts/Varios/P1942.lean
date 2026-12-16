import Law.Common

/-!
# Miscellaneous acts, batch 1942

Articles from DL 275/2009 (ISCPSI statute), DL 52/2009 (Dia da Defesa Nacional, transitional regime),
DL 76/2010 (accessory sanctions), DL 103/2010 (environmental quality standards for surface water),
DL 155/2012 (Olympic and Paralympic properties), DL 240/2015 (ISS establishments transferred to the SCML),
DL 45/2016 (polytechnic teaching staff, transitional regime) and DL 109/2017 (pharmaceutical career).

## Articles formalized
* DL 275/2009 [anexo] art. 13 (director of administration services: recruitment from intendentes, 3-year
  renewable commission; renewal regime by the chain n.º 4 → art. 7 n.os 4-5 → art. 6 n.os 4-5), art. 26
  (police teaching staff: eligibility, invitation by the director backed by a majority of the scientific
  council members).
* DL 52/2009 art. 3: two-year transitional period from the entry into force of LO 1/2008; voluntary attendance
  without registration during it.
* DL 76/2010 [decreto] art. 14: accessory sanctions a)-f), at most two years for a)-e) from res judicata.
* DL 103/2010 [decreto] art. 4 (application dates by substance group, monitoring frequencies, TPH NQA-MA
  10 µg/l), art. 7-A (substance groups for supplementary maps, reduced monitoring, three-year frequency),
  art. 8 (inventory timetable and reference periods), art. 10-A (watch list: station count, start, minimum
  period, report deadlines).
* DL 155/2012 art. 8 (10 working days, extendable once), art. 9 (coima frames), art. 11 (60/20/10/10 split).
* DL 240/2015 [decreto] arts. 2, 3, 4, 5, 7 (transfer conditions, deadlines, tacit consent, option window,
  entry into force).
* DL 45/2016 arts. 2, 3, 5, 6 (extension to 2018-08-31, renewal, scope, suspensions, integration and
  probation, public examination window).
* DL 109/2017 [decreto] arts. 12, 16, 17, 19 (admission, probation, training leave, direction eligibility).

## Modelling choices and readings
* Calendar day counts use `Date.addDays`; months and years clamp the day to the month length. Working days
  (DL 155/2012 art. 8, DL 109/2017 art. 17) are inputs already counted in working days.
* Judgment facts ("casos devidamente justificados", "fase adiantada", "reconhecido currículo", expert opinion,
  gravity and fault) are Boolean inputs.
* Dates not in the DB are parameters: entry into force of LO 1/2008 and of DL 103/2010 (watch-list start).
* DL 275/2009 art. 13 n.º 4 points to art. 7 n.os 4-5; art. 7 n.º 4 in turn points to art. 6 n.os 4-5 (renewal
  communicated ≥ 30 days before the term, competent entity informed ≥ 90 days before; otherwise automatic
  cessation) and art. 7 n.º 5 allows termination at any time. Both are encoded.
* DL 103/2010 art. 10-A n.º 4 "arredondado ao número inteiro seguinte" is read as ceiling; the "strictly next
  integer" reading differs only at exact multiples (`dl103_station_readings_differ_iff`).
* DL 45/2016 art. 3 "ficam suspensos" is modelled as pushing the deadline by the suspended days.
* DL 45/2016 art. 6 "há mais de 15 anos" is read as start date + 15 years strictly before entry into force
  (2016-08-18, art. 9: day after publication on 2016-08-17).
* DL 109/2017 art. 19 n.º 1 "sendo exigido, neste último caso" is read as applying to the farmacêutico
  assistente only (the last-named category); the wider reading (both exceptional categories) is also
  given and the cases where they differ are proved (`dl109_dir_readings_differ`).

## Notes (not findings)
* DL 103/2010 art. 7-A n.º 5 says "Nos termos do disposto no n.º 17 do artigo 4.º" for three-yearly
  monitoring, but art. 4 n.º 17 is the TPH standard; the three-yearly reference frequency is in art. 4
  n.º 15. Both give three years (`dl103_three_year_frequencies_agree`), so the slip changes nothing.
* DL 103/2010 art. 7-A n.º 4 measures "menos intensivamente do que o exigido ... nos termos do n.º 13 do
  artigo 4.º"; n.º 13 is about electronic publication, the yearly frequency is in n.º 11. Read as n.º 11.
* DL 103/2010 art. 7-A n.º 1 c) and b) repeat exactly the substance sets of art. 4 n.os 2 and 3, and 7-A
  n.º 1 a) equals the reduced-monitoring set of n.º 4 and lies inside the art. 4 n.º 14 attention list
  (`dl103_groups_consistent`).
* DL 240/2015 art. 5 n.º 3 counts the 30-day option from publication, while the decree enters into force 15
  days after publication (art. 7): only 15 days of the window fall after entry into force
  (`dl240_option_window_after_entry`).
* DL 155/2012 art. 9 n.º 2 punishes preparatory acts with the same frame as the violation of art. 4 itself.
* DL 52/2009 art. 3 is a spent transitional rule (two years from 2008); DL 240/2015 art. 3's cession ended on
  2025-09-30. They are encoded as written.

## Findings
None.

## Left out
DL 275/2009 art. 13 n.os 1-2 (competences, RI); DL 103/2010 art. 4 n.os 5-10, 12-14, 16 and art. 7-A n.os
2-3 (planning content and references to the Lei da Água); art. 8 n.os 1-2, 4, 8; art. 10-A n.os 5, 10;
DL 155/2012 art. 8 n.os 1-3 (procedure); DL 240/2015 art. 2 n.os 1, 4, 6-7, 9-10 and art. 3 n.os 3-4;
DL 45/2016 art. 5 rankings beyond category and probation; DL 109/2017 art. 17 n.os 1-2.
-/

namespace Law.Acts.Varios.P1942

open Law

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- `a` is at least `n` calendar days before `b`. -/
def atLeastDaysBefore (a b : Date) (n : Nat) : Bool := decide (a.toDays + n ≤ b.toDays)

/-! ## DL 275/2009 [anexo] arts. 13 and 26 -/

/-- Source: DL 275/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Recruitment by choice among intendentes. -/
def dl275_adminDirectorEligible (isIntendente : Bool) : Bool := isIntendente

/-- Source: DL 275/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Commission of three years, renewable. -/
def dl275_adminCommissionEnd (start : Date) : Date := addYears start 3

/-- Source: DL 275/2009 [anexo] art. 6 n.os 4-5 (vigor 1900-01-01), applied via art. 7 n.º 4 and art. 13 n.º 4. Renewal requires the competent entity informed ≥ 90 days and the holder notified ≥ 30 days before the term; otherwise the commission ceases automatically at its end. -/
def dl275_commissionRenewed (term : Date) (renewalDecided : Bool)
    (entityInformedOn notifiedOn : Option Date) : Bool :=
  renewalDecided &&
  (match entityInformedOn with | some d => atLeastDaysBefore d term 90 | none => false) &&
  (match notifiedOn with | some d => atLeastDaysBefore d term 30 | none => false)

/-- Source: DL 275/2009 [anexo] art. 7 n.º 5 (vigor 1900-01-01), applied via art. 13 n.º 4. The commission is in force on `t` unless it reached its term or was ended at any time by the director nacional. -/
def dl275_commissionInForce (start t : Date) (endedByDispatch : Bool) : Bool :=
  !endedByDispatch && decide (start ≤ t) && decide (t < dl275_adminCommissionEnd start)

theorem dl275_no_info_no_renewal (term : Date) (b : Bool) (n : Option Date) :
    dl275_commissionRenewed term b none n = false := by
  cases b <;> simp [dl275_commissionRenewed]

/-- Source: DL 275/2009 [anexo] art. 26 n.º 1 (vigor 2022-01-13). Police teachers: police officers with a higher academic degree and recognised curriculum in the subjects. -/
def dl275_policeTeacherEligible (isPoliceOfficer hasHigherDegree recognisedCurriculum : Bool) : Bool :=
  isPoliceOfficer && hasHigherDegree && recognisedCurriculum

/-- Source: DL 275/2009 [anexo] art. 26 n.os 2-3 (vigor 2022-01-13). Invitation by the director, grounded on an opinion signed by the majority of the scientific council members, who received the CV beforehand. -/
def dl275_invitationValid (byDirector cvProvided : Bool) (councilMembers signers : Nat) : Bool :=
  byDirector && cvProvided && decide (councilMembers < 2 * signers) && decide (signers ≤ councilMembers)

theorem dl275_half_not_enough (n : Nat) : dl275_invitationValid true true (2 * n) n = false := by
  simp [dl275_invitationValid]

/-! ## DL 52/2009 art. 3 -/

/-- Source: DL 52/2009 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Extension of Dia da Defesa Nacional attendance to women: at most two years from the entry into force of LO 1/2008 (a parameter). -/
def dl52_transitionEnd (lo1_2008Entry : Date) : Date := addYears lo1_2008Entry 2

/-- Source: DL 52/2009 [corpo] art. 3 n.º 2 (vigor 1900-01-01). During the transitional period women may attend voluntarily without asking for registration. -/
def dl52_voluntaryWithoutRegistration (lo1_2008Entry t : Date) (female : Bool) : Bool :=
  female && decide (lo1_2008Entry ≤ t) && decide (t < dl52_transitionEnd lo1_2008Entry)

/-! ## DL 76/2010 [decreto] art. 14 -/

/-- Accessory sanctions of art. 14 n.º 1 a)-f). -/
inductive Accessory
  | interdicaoProfissao | privacaoSubsidio | privacaoFeiras | encerramento | suspensaoLicencas | perdaObjectos
  deriving DecidableEq, Repr

/-- Source: DL 76/2010 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Accessory sanctions only together with a coima, when gravity and fault justify. -/
def dl76_accessoryAllowed (withCoima gravityAndFaultJustify : Bool) : Bool := withCoima && gravityAndFaultJustify

/-- Source: DL 76/2010 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Maximum duration in years: two for a)-e); none set for f). -/
def dl76_maxYears : Accessory → Option Nat
  | .perdaObjectos => none
  | _ => some 2

/-- Source: DL 76/2010 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A sanction ending on `e` respects the limit counted from res judicata `rj`. -/
def dl76_durationOk (s : Accessory) (rj e : Date) : Bool :=
  match dl76_maxYears s with
  | some k => decide (e ≤ addYears rj k)
  | none => true

/-! ## DL 103/2010 [decreto] arts. 4, 7-A, 8, 10-A -/

/-- Source: DL 103/2010 [decreto] art. 4 n.º 2 (vigor 2015-10-08). Substances with revised NQA. -/
def dl103_revised : List Nat := [2, 5, 15, 20, 22, 23, 28]

/-- Source: DL 103/2010 [decreto] art. 4 n.º 3 (vigor 2015-10-08). Newly identified substances 34) to 45). -/
def dl103_new : List Nat := (List.range 12).map (· + 34)

/-- Source: DL 103/2010 [decreto] art. 4 n.º 6 (vigor 2015-10-08). Substances with biota NQA. -/
def dl103_biota : List Nat := [5, 15, 16, 17, 21, 28, 34, 35, 37, 43, 44]

/-- Source: DL 103/2010 [decreto] art. 4 n.º 14 (vigor 2015-10-08). Substances given special attention in long-term trend analysis. -/
def dl103_trendAttention : List Nat :=
  [2, 5, 6, 7, 12, 15, 16, 17, 18, 20, 21, 26, 28, 30, 34, 35, 36, 37, 43, 44]

/-- Source: DL 103/2010 [decreto] art. 4 n.os 2-3 (vigor 2015-10-08). Date from which the annex II part A NQA apply, for the phased groups. -/
def dl103_nqaFrom (n : Nat) : Option Date :=
  if n ∈ dl103_revised then some ⟨2015, 12, 22⟩
  else if n ∈ dl103_new then some ⟨2018, 12, 22⟩
  else none

/-- Source: DL 103/2010 [decreto] art. 4 n.os 2-3 (vigor 2015-10-08). Target date for good chemical status for the phased groups. -/
def dl103_goodStatusBy (n : Nat) : Option Date :=
  if n ∈ dl103_revised then some ⟨2021, 12, 22⟩
  else if n ∈ dl103_new then some ⟨2027, 12, 22⟩
  else none

/-- Source: DL 103/2010 [decreto] art. 4 n.º 4 (vigor 2015-10-08). Deadlines for the new substances: monitoring and preliminary programme, final programme, its operation. -/
def dl103_newSubstanceDeadlines : List Date := [⟨2018, 12, 22⟩, ⟨2021, 12, 22⟩, ⟨2024, 12, 22⟩]

/-- Source: DL 103/2010 [decreto] art. 4 n.º 11 (vigor 2015-10-08). Maximum interval (months) between sediment/biota monitorings: one year, unless experts justify otherwise. -/
def dl103_matrixMonitoringMonths (expertsJustifyOther : Bool) : Option Nat :=
  if expertsJustifyOther then none else some 12

/-- Source: DL 103/2010 [decreto] art. 4 n.º 15 (vigor 2015-10-08). Reference trend-monitoring frequency: every three years, longer only with expert justification. -/
def dl103_trendMonitoringYears (expertsJustifyLonger : Bool) : Option Nat :=
  if expertsJustifyLonger then none else some 3

/-- Source: DL 103/2010 [decreto] art. 4 n.º 17 (vigor 2015-10-08). TPH (C10-C40) NQA-MA of 10 µg/l; annual mean given in ng/l. -/
def dl103_tphCompliant (annualMeanNgPerL : Nat) : Bool := decide (annualMeanNgPerL ≤ 10000)

/-- Source: DL 103/2010 [decreto] art. 7-A n.º 1 a) (vigor 2015-10-08). Ubiquitous PBT substances. -/
def dl103_ubiquitousPBT : List Nat := [5, 21, 28, 30, 35, 37, 43, 44]

/-- Source: DL 103/2010 [decreto] art. 7-A n.º 1 b) (vigor 2015-10-08). Newly identified substances. -/
def dl103_mapNew : List Nat := (List.range 12).map (· + 34)

/-- Source: DL 103/2010 [decreto] art. 7-A n.º 1 c) (vigor 2015-10-08). Substances with revised, stricter NQA. -/
def dl103_mapRevised : List Nat := [2, 5, 15, 20, 22, 23, 28]

/-- Source: DL 103/2010 [decreto] art. 7-A n.º 4 (vigor 2015-10-08). Substances that may be monitored less intensively, if monitoring is representative and baseline data are statistically robust. -/
def dl103_reducedMonitoring (n : Nat) (representative robustBaseline : Bool) : Bool :=
  decide (n ∈ [5, 21, 28, 30, 35, 37, 43, 44]) && representative && robustBaseline

/-- Source: DL 103/2010 [decreto] art. 7-A n.º 5 (vigor 2015-10-08). Monitoring every three years unless experts justify another frequency. -/
def dl103_7A_monitoringYears (expertsJustifyOther : Bool) : Option Nat :=
  if expertsJustifyOther then none else some 3

theorem dl103_groups_consistent :
    dl103_mapRevised = dl103_revised ∧ dl103_mapNew = dl103_new ∧
    (∀ n ∈ dl103_ubiquitousPBT, n ∈ dl103_trendAttention) ∧
    (∀ n ∈ dl103_ubiquitousPBT, dl103_reducedMonitoring n true true = true) := by
  decide

theorem dl103_three_year_frequencies_agree (b : Bool) :
    dl103_7A_monitoringYears b = dl103_trendMonitoringYears b := by
  cases b <;> rfl

theorem dl103_phased_groups_disjoint : ∀ n ∈ dl103_revised, n ∉ dl103_new := by decide

/-- Source: DL 103/2010 [decreto] art. 8 n.º 5 (vigor 2015-10-08). First inventory in 2011, reference year between 2008 and 2010. -/
def dl103_firstInventoryOk (inventoryYear refYear : Nat) : Bool :=
  inventoryYear == 2011 && decide (2008 ≤ refYear) && decide (refYear ≤ 2010)

/-- Source: DL 103/2010 [decreto] art. 8 n.º 6 (vigor 2015-10-08). Review years: 2013 and every six years thereafter. -/
def dl103_isReviewYear (y : Nat) : Bool := decide (2013 ≤ y) && (y - 2013) % 6 == 0

/-- Source: DL 103/2010 [decreto] art. 8 n.º 7 (vigor 2015-10-08). Reference years for updated inventories: the year before the analysis concludes, or (for priority substances / Reg. 1107/2009 pollutants, at option) the three previous years averaged. -/
def dl103_referenceYears (conclusionYear : Nat) (pppSubstance useAverage : Bool) : List Nat :=
  if pppSubstance && useAverage then [conclusionYear - 3, conclusionYear - 2, conclusionYear - 1]
  else [conclusionYear - 1]

theorem dl103_review_years : dl103_isReviewYear 2019 = true ∧ dl103_isReviewYear 2025 = true ∧
    dl103_isReviewYear 2024 = false := by decide

/-- `⌈a / b⌉` for `b > 0`. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DL 103/2010 [decreto] art. 10-A n.º 4 (vigor 2015-10-08). Watch-list stations: 2 + ⌈area km² / 60 000⌉ + ⌈population / 5 000 000⌉. -/
def dl103_stations (areaKm2 population : Nat) : Nat :=
  2 + ceilDiv areaKm2 60000 + ceilDiv population 5000000

/-- Alternative reading of "arredondado ao número inteiro seguinte": strictly the next integer. -/
def dl103_stationsNext (areaKm2 population : Nat) : Nat :=
  2 + (areaKm2 / 60000 + 1) + (population / 5000000 + 1)

theorem dl103_station_readings_differ_iff (a p : Nat) :
    dl103_stations a p = dl103_stationsNext a p ↔ (a % 60000 ≠ 0 ∧ p % 5000000 ≠ 0) := by
  unfold dl103_stations dl103_stationsNext ceilDiv
  omega

theorem dl103_stations_mono (a a' p p' : Nat) (ha : a ≤ a') (hp : p ≤ p') :
    dl103_stations a p ≤ dl103_stations a' p' := by
  unfold dl103_stations ceilDiv
  have h1 : (a + 60000 - 1) / 60000 ≤ (a' + 60000 - 1) / 60000 := Nat.div_le_div_right (by omega)
  have h2 : (p + 5000000 - 1) / 5000000 ≤ (p' + 5000000 - 1) / 5000000 := Nat.div_le_div_right (by omega)
  omega

/-- Source: DL 103/2010 [decreto] art. 10-A n.os 2-3 (vigor 2015-10-08). Monitoring start: the decree's entry into force for the first list (parameter); within six months of inclusion for later lists. -/
def dl103_startDeadline (firstList : Bool) (decreeEntry inclusion : Date) : Date :=
  if firstList then decreeEntry else addMonths inclusion 6

/-- Source: DL 103/2010 [decreto] art. 10-A n.os 1 and 5 (vigor 2015-10-08). Monitoring lasts at least 12 months and samples at least once a year (unless n.º 6 exemption: sufficient data and compliant methodology). -/
def dl103_watchMonitoringOk (start stop : Date) (samplesPerYear : Nat)
    (sufficientData compliantMethod : Bool) : Bool :=
  (sufficientData && compliantMethod) ||
  (decide (addMonths start 12 ≤ stop) && decide (1 ≤ samplesPerYear))

/-- Source: DL 103/2010 [decreto] art. 10-A n.os 7-9 (vigor 2015-10-08). First report within 21 months of the list's elaboration (first list) or the substance's inclusion (later lists); then yearly. -/
def dl103_reportDeadline (listOrInclusion : Date) (k : Nat) : Date :=
  addMonths listOrInclusion (21 + 12 * k)

/-! ## DL 155/2012 arts. 8, 9, 11 -/

/-- Source: DL 155/2012 [corpo] art. 8 n.os 4-5 (vigor 2019-12-13). The customs intervention lapses if no court action (with seizure request) is started within 10 working days of notification to the COP/CPP, extendable once by an equal period when justified. -/
def dl155_interventionLapsed (workingDaysElapsed : Nat) (actionStarted extendedJustified : Bool) : Bool :=
  !actionStarted && decide ((if extendedJustified then 20 else 10) < workingDaysElapsed)

theorem dl155_never_beyond_20 (w : Nat) (e : Bool) (h : 20 < w) :
    dl155_interventionLapsed w false e = true := by
  cases e <;> simp [dl155_interventionLapsed] <;> omega

/-- Kind of offender. -/
inductive Offender | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 155/2012 [corpo] art. 9 n.os 1-2 (vigor 2019-12-13). Coima frame (cents) for violating art. 4 or preparing it: 3 000-30 000 € (coletiva), 750-3 500 € (singular). -/
def dl155_frame : Offender → Cents × Cents
  | .coletiva => (300000, 3000000)
  | .singular => (75000, 350000)

/-- Source: DL 155/2012 [corpo] art. 9 n.os 1-2 (vigor 2019-12-13). Whether a coima is within the frame. -/
def dl155_coimaOk (o : Offender) (c : Cents) : Bool :=
  decide ((dl155_frame o).1 ≤ c) && decide (c ≤ (dl155_frame o).2)

/-- Beneficiaries of the coimas. -/
inductive Beneficiary | estado | ipdj | asae | inpi
  deriving DecidableEq, Repr

/-- Source: DL 155/2012 [corpo] art. 11 (vigor 1900-01-01). Share of coima proceeds (milli-percent): 60 % State, 20 % IPDJ, 10 % ASAE, 10 % INPI. -/
def dl155_share : Beneficiary → Rate
  | .estado => 60000 | .ipdj => 20000 | .asae => 10000 | .inpi => 10000

theorem dl155_shares_exhaust (x : Cents) :
    scaled x (dl155_share .estado) + scaled x (dl155_share .ipdj) + scaled x (dl155_share .asae) +
      scaled x (dl155_share .inpi) = scaled x 100000 := by
  simp only [scaled, dl155_share]; omega

/-! ## DL 240/2015 [decreto] arts. 2, 3, 4, 5, 7 -/

/-- Source: DL 240/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 15 days after publication (2015-10-14). -/
def dl240_entry : Date := (⟨2015, 10, 14⟩ : Date).addDays 15

/-- Source: DL 240/2015 [decreto] art. 2 n.º 8 (vigor 1900-01-01). ISS inventory within 30 days of entry into force. -/
def dl240_inventoryDeadline : Date := dl240_entry.addDays 30

/-- Source: DL 240/2015 [decreto] art. 2 n.º 11 (vigor 1900-01-01). Protocol for annex II establishments that cannot stay in their buildings, within one year of entry into force. -/
def dl240_protocolDeadline : Date := addYears dl240_entry 1

/-- Status of an establishment towards the SCML. -/
inductive Status | definitive | possessionOnly | temporaryManagement
  deriving DecidableEq, Repr

/-- Source: DL 240/2015 [decreto] art. 2 n.os 1-3 (vigor 1900-01-01). Annex I: definitive transfer; annex II: definitive once registry regularised or free of burdens, possession meanwhile. -/
def dl240_status (annexI registryRegularised freeOfBurdens : Bool) : Status :=
  if annexI || registryRegularised || freeOfBurdens then .definitive else .possessionOnly

/-- Source: DL 240/2015 [decreto] art. 2 n.os 5 and 9 (vigor 1900-01-01). Property passes free of charge; registration costs borne by the SCML. -/
def dl240_transferPriceToScml : Cents := 0

/-- Source: DL 240/2015 [decreto] art. 3 n.os 1-2 and 7 (vigor 2025-01-01). Annex III management ceded until 2025-09-30, by which date the definitive transfer to the SCML is made. -/
def dl240_cessionEnd : Date := ⟨2025, 9, 30⟩

/-- Source: DL 240/2015 [decreto] art. 3 n.os 6-7 (vigor 2025-01-01). A definitive transfer is properly made if communicated to the SCML ≥ 60 days in advance and made by the end of the cession. -/
def dl240_transferOk (communicated transfer : Date) : Bool :=
  atLeastDaysBefore communicated transfer 60 && decide (transfer ≤ dl240_cessionEnd)

theorem dl240_last_communication :
    dl240_transferOk ⟨2025, 8, 1⟩ dl240_cessionEnd = true ∧
    dl240_transferOk ⟨2025, 8, 2⟩ dl240_cessionEnd = false := by decide

/-- Outcome of an SCML communication under art. 4. -/
inductive Art4Outcome | tacitConsent | agreed | toMinister
  deriving DecidableEq, Repr

/-- Source: DL 240/2015 [decreto] art. 4 n.os 1-3 (vigor 1900-01-01). No written reply within 30 days = consent; an objection without agreement goes to the minister. -/
def dl240_art4 (communicated : Date) (writtenReply : Option Date) (objects agreementReached : Bool) :
    Art4Outcome :=
  match writtenReply with
  | some r => if decide (r ≤ communicated.addDays 30) then
                (if objects && !agreementReached then .toMinister else .agreed)
              else .tacitConsent
  | none => .tacitConsent

/-- Source: DL 240/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Option for an individual employment contract within 30 days of publication. -/
def dl240_optionDeadline : Date := (⟨2015, 10, 14⟩ : Date).addDays 30

/-- Source: DL 240/2015 [decreto] art. 5 n.os 1 and 5 (vigor 1900-01-01). Annex I/II workers move to the SCML residual staff map; annex III workers keep their status. -/
def dl240_toResidualMap (annexIorII : Bool) : Bool := annexIorII

theorem dl240_option_window_after_entry :
    dl240_entry = ⟨2015, 10, 29⟩ ∧ dl240_optionDeadline = ⟨2015, 11, 13⟩ ∧
    dl240_entry.addDays 15 = dl240_optionDeadline := by decide +kernel

/-! ## DL 45/2016 arts. 2, 3, 5, 6 -/

/-- Source: DL 45/2016 [corpo] art. 9 (vigor 1900-01-01). Entry into force the day after publication (2016-08-17). -/
def dl45_entry : Date := (⟨2016, 8, 17⟩ : Date).addDays 1

/-- Teacher categories in DL 45/2016. -/
inductive Cat | assistente | eqAssistente | eqAdjunto | eqCoordenador
  deriving DecidableEq, Repr

/-- Teacher facts. -/
structure Teacher where
  fullTimeAt207Entry : Bool      -- tempo integral / dedicação exclusiva at DL 207/2009 entry
  hiredIn2009_2010 : Bool        -- n.º 2: hiring in progress, contract in 2009-2010
  laterPartTimeGapDays : Option Nat  -- n.º 4: later part-time, with interruption of so many days
  suspendedForGrant : Bool       -- n.º 5

/-- Source: DL 45/2016 [corpo] art. 2 n.os 1, 2, 4, 5 (vigor 2017-08-14). Teachers covered by the extension (interruption ≤ 3 months read as ≤ 90 days). -/
def dl45_covered (t : Teacher) : Bool :=
  t.fullTimeAt207Entry || t.hiredIn2009_2010 || t.suspendedForGrant ||
  (match t.laterPartTimeGapDays with | some g => t.fullTimeAt207Entry && decide (g ≤ 90) | none => false)

/-- Source: DL 45/2016 [corpo] art. 2 n.º 1 (vigor 2017-08-14). Extended deadline for the doctorate / specialist title and for the fixed-term contracts. -/
def dl45_extendedTo : Date := ⟨2018, 8, 31⟩

/-- Source: DL 45/2016 [corpo] art. 2 n.os 3 and 7 (vigor 2017-08-14). Contract end: renewable once for one year if in an advanced phase; further until the exams if requested and awaiting the jury or the exam. -/
def dl45_contractEnd (advancedPhase : Bool) (examPending : Option Date) : Date :=
  let base := if advancedPhase then addYears dl45_extendedTo 1 else dl45_extendedTo
  match examPending with
  | some e => if decide (base ≤ e) then e else base
  | none => base

/-- Source: DL 45/2016 [corpo] art. 2 n.º 6 (vigor 2017-08-14). Teachers of n.º 4 are hired part-time unless the institution decides, with reasons, full-time. -/
def dl45_fullTimeHire (institutionDecidesFullTime : Bool) : Bool := institutionDecidesFullTime

/-- Source: DL 45/2016 [corpo] art. 2 n.º 8 (vigor 2017-08-14). Teaching dispensation for the doctorate: at most two semesters, only if not enjoyed before. -/
def dl45_dispensationOk (hadDispensation : Bool) (semesters : Nat) (reasonedDecision : Bool) : Bool :=
  !hadDispensation && reasonedDecision && decide (semesters ≤ 2)

/-- Suspension causes of art. 3. -/
structure Suspension where
  pregnancyRiskOrInterruption : Bool
  adoptionOrParentalLeave : Bool
  sickAbsenceDays : Nat
  art41Functions : Bool

/-- Source: DL 45/2016 [corpo] art. 3 (vigor 1900-01-01). Deadlines are suspended during these situations (sick absence only above 90 days). -/
def dl45_suspended (s : Suspension) : Bool :=
  s.pregnancyRiskOrInterruption || s.adoptionOrParentalLeave || decide (90 < s.sickAbsenceDays) ||
  s.art41Functions

/-- Source: DL 45/2016 [corpo] art. 3 (vigor 1900-01-01). A deadline pushed by the days of suspension. -/
def dl45_deadlineWithSuspension (deadline : Date) (suspendedDays : Nat) : Date :=
  deadline.addDays suspendedDays

theorem dl45_sick_90_not_enough (a b c : Bool) :
    dl45_suspended ⟨false, false, 90, false⟩ = false ∧ dl45_suspended ⟨a, b, 91, c⟩ = true := by
  cases a <;> cases b <;> cases c <;> decide

/-- Target categories. -/
inductive Target | professorAdjunto | professorCoordenador
  deriving DecidableEq, Repr

/-- Source: DL 45/2016 [corpo] art. 5 n.º 1 (vigor 2017-08-14). Transition to an open-ended contract: target category and probation in years (followed by ECPDESP art. 10-B or art. 10). -/
def dl45_integration : Cat → Target × Nat
  | .assistente | .eqAssistente | .eqAdjunto => (.professorAdjunto, 5)
  | .eqCoordenador => (.professorCoordenador, 1)

/-- Source: DL 45/2016 [corpo] art. 5 n.os 1-5 (vigor 2017-08-14). Entitlement to integration: degree obtained in the extension/renewal period (n.º 1); doctor at DL 207/2009 entry but missed the time requirement (n.º 2); degree by this decree's entry but missed time requirements (n.os 3-4); n.º 5 part-time cases. -/
def dl45_integrates (covered : Bool) (degreeDate : Option Date) (doctorAt207Entry missedTimeReq : Bool)
    (contractEnd : Date) : Bool :=
  match degreeDate with
  | some d => (covered && decide (d ≤ contractEnd)) ||
              (missedTimeReq && (doctorAt207Entry || decide (d ≤ dl45_entry)))
  | none => doctorAt207Entry && missedTimeReq

/-- Source: DL 45/2016 [corpo] art. 5 n.º 6 (vigor 2017-08-14). Teachers of n.º 5 (later part-time) are integrated full-time. -/
def dl45_integratedFullTime (n5Case : Bool) : Bool := n5Case

/-- Source: DL 45/2016 [corpo] art. 6 n.º 1 (vigor 2017-08-14). More than 15 years full-time at entry into force; request until 2017-12-31. -/
def dl45_art6RequestOk (fullTimeSince request : Date) (cat : Cat) : Bool :=
  let _ := cat
  decide (addYears fullTimeSince 15 < dl45_entry) && decide (request ≤ ⟨2017, 12, 31⟩)

/-- Source: DL 45/2016 [corpo] art. 6 n.º 2 (vigor 2017-08-14). On approval, open-ended contract in the same category. -/
def dl45_art6Outcome (cat : Cat) (approved : Bool) : Option Cat := if approved then some cat else none

theorem dl45_art6_cutoff (c : Cat) :
    dl45_art6RequestOk ⟨2001, 8, 17⟩ ⟨2017, 1, 1⟩ c = true ∧
    dl45_art6RequestOk ⟨2001, 8, 18⟩ ⟨2017, 1, 1⟩ c = false := by
  cases c <;> decide

/-! ## DL 109/2017 [decreto] arts. 12, 16, 17, 19 -/

/-- Pharmaceutical career categories. -/
inductive Farm | assistente | assessor | assessorSenior
  deriving DecidableEq, Repr

/-- Source: DL 109/2017 [decreto] art. 12 (vigor 1900-01-01). Admission: assistente needs the specialist degree; assessor 6 years as assistente; assessor sénior 4 years as assessor. -/
def dl109_admissible (c : Farm) (specialist : Bool) (yearsAssistente yearsAssessor : Nat) : Bool :=
  match c with
  | .assistente => specialist
  | .assessor => decide (6 ≤ yearsAssistente)
  | .assessorSenior => decide (4 ≤ yearsAssessor)

theorem dl109_ten_years_to_senior (a b : Nat) (h1 : dl109_admissible .assessor false a 0 = true)
    (h2 : dl109_admissible .assessorSenior false 0 b = true) : 10 ≤ a + b := by
  simp [dl109_admissible] at h1 h2; omega

/-- Source: DL 109/2017 [decreto] art. 16 (vigor 1900-01-01). Probation of 90 days, deemed served if immediately preceded, same service and functions, by a fixed-term contract of ≥ 90 days. -/
def dl109_probationDays (precededImmediately sameServiceAndFunctions : Bool) (priorFixedTermDays : Nat) : Nat :=
  if precededImmediately && sameServiceAndFunctions && decide (90 ≤ priorFixedTermDays) then 0 else 90

/-- Source: DL 109/2017 [decreto] art. 17 n.os 3-4 (vigor 1900-01-01). Paid training leave: at most 15 working days a year, unless an IRCT says otherwise or the minister grants more on a reasoned proposal of interest to the service. -/
def dl109_leaveOk (workingDays : Nat) (irctAllows ministerGrants reasoned serviceInterest : Bool) : Bool :=
  decide (workingDays ≤ 15) || irctAllows || (ministerGrants && reasoned && serviceInterest)

/-- Source: DL 109/2017 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Direction / coordination: preferably assessor sénior; exceptionally (reasoned) assessor or assistente, the 5-year requirement read as applying to the assistente only. -/
def dl109_directionEligible (c : Farm) (exceptionalReasoned : Bool) (yearsInArea : Nat) : Bool :=
  match c with
  | .assessorSenior => true
  | .assessor => exceptionalReasoned
  | .assistente => exceptionalReasoned && decide (5 ≤ yearsInArea)

/-- Source: DL 109/2017 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Wider reading: the 5-year requirement applies to both exceptional categories. -/
def dl109_directionEligibleWide (c : Farm) (exceptionalReasoned : Bool) (yearsInArea : Nat) : Bool :=
  match c with
  | .assessorSenior => true
  | _ => exceptionalReasoned && decide (5 ≤ yearsInArea)

theorem dl109_dir_readings_differ (c : Farm) (e : Bool) (y : Nat) :
    dl109_directionEligible c e y ≠ dl109_directionEligibleWide c e y ↔
      (c = .assessor ∧ e = true ∧ y < 5) := by
  cases c <;> cases e <;> simp [dl109_directionEligible, dl109_directionEligibleWide] <;> omega

/-- Source: DL 109/2017 [decreto] art. 19 n.os 2-3 (vigor 1900-01-01). Commission of three years renewable for equal periods; direction prevails over clinical activity if incompatible. -/
def dl109_directionCommissionEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

end Law.Acts.Varios.P1942
