import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1847: DL 70/2021 (ensino doméstico / individual), Diretiva ERSE 6/2025 anexo (Leilões a prazo
# PRG), Lei 23/2012 (transitional rules of the 2012 Labour Code revision), Lei 61/2014 anexo (conversion of
# deferred tax assets), Portaria 209/2017 (electronic court certificates)

## Articles formalized
* DL 70/2021 [decreto] art. 11 (enrolment decision: 15 / 10 / 5 / 15 business-day deadlines, notification,
  conditional enrolment, protocol proposal and negotiation, refusal grounds, hearing, appeal and its addressee),
  art. 12 (protocol: duration, mandatory contents, bilingual teaching, school insurance, remote session, deposit),
  art. 14 (cancellation grounds, hearing, transfer effective on the 10th business day, appeal, suspensive effect),
  art. 18 (summary appraisal within 10 business days).
* Diretiva 6/2025 [anexo] art. 5 (35 % cap, 5 % arrears exclusion, prior qualification), art. 7 (≤ 5 blocks,
  integer MWh, price with two decimals), art. 14 (notice 8 / 14 days, qualification and homologation timetable,
  reserve-price changes, results), art. 15 (publication within 2 business days), art. 16 (settlement proof by
  18h00 of the 5th business day before delivery; > 5 breaches), art. 17 (who pays; 30-day proposal),
  art. 18 (10th business day reporting, 15 December indicative programme).
* Lei 23/2012 [corpo] art. 7 n.º 4 (suspension until 2014-12-31), art. 10 (holidays eliminated from 2013-01-01,
  reassessment within five years, 2012-12-15 information duty).
* Lei 61/2014 [anexo] art. 3 (general meeting approval), art. 4 (deduction capped by taxable profit, FIFO
  carry-forward, exclusions at 2 % / 10 %), art. 8 (reserve = credit + 10 %), art. 9 (number of conversion rights,
  reference value, 0,01 € floor), art. 11 (subscription price vs nominal value, reserve adjustment, premium,
  three-year limit, six-month balance), art. 15 (semi-annual report, ten-year window).
* Portaria 209/2017 [corpo] art. 5 (4-hour access code), art. 7 (automatic issue, 10-day payment), art. 9
  (20 MB cap and its exception), art. 10 (one-year availability, six-month code validity).

## Modelling choices and readings
* Days are `Date.toDays` numbers; business-day periods use `Law.Prazos.addC C.biz` over a calendar `C : Cal`
  (day of the event excluded). "a contar da data de registo" and "a contar do dia útil seguinte" thus give the
  same last day. "N-th business day before" is `subC` (backward search, same fuel `W`).
* Diretiva 6/2025 times are minutes since day 0 (`stamp day hh mm`); "24 horas" and "12 horas" are calendar hours.
  Quantities are in kWh (1 MWh = 1000 kWh) and prices in thousandths of a euro per MWh, so the art. 7 format rules
  are divisibility checks. Art. 5 n.º 1 "não pode adquirir mais do que 35 %" is `100·acquired ≤ 35·offered`;
  n.º 4 "superior a 5 %" is strict.
* Lei 61/2014: money in units of 10⁻⁵ cent (`Cents × Rate`, `Rate` in milli-percent), so the 10 % markup is exact.
  The statute states no rounding of the reference value per share or of the number of rights; we use floor
  division and say so. Art. 4 amounts are per vintage, oldest first (n.º 5). Art. 11 n.º 5 "três anos" and
  n.º 6 b) "seis meses" use the CC month arithmetic: `Law.Prazos.addMonths` for the first, and
  `Law.Prazos.mesesAntes` for the second, a distance measured back from the request.
* DL 70/2021 art. 11 n.º 8 "designadamente": the listed grounds are sufficient, not exhaustive (`otherGround`).
  Judgment inputs ("casos excecionais, devidamente justificados", "prejuízos irreparáveis") are `Bool`s.
* Portaria 209/2017 art. 7 n.º 3 "prazo de 10 dias" is counted as continuous days (no counting regime is stated
  in the article). Art. 9: 1 MB = 10⁶ bytes; n.º 2 "integre uma única peça ... que por si só tenha uma dimensão
  superior" is read as: the certificate contains one piece only, and that piece exceeds 20 MB (`sizeAllowed`);
  the other reading (contains some piece over 20 MB) differs exactly when an oversized piece comes with others
  (`size_readings_differ`).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Theorems
* `domestic_refusal_no_slack`: in ensino doméstico, if the director awaits the 5-business-day pedagogical opinion
  (art. 11 n.º 2) before the ≥ 10-business-day hearing (n.º 9), a refusal can only be decided on the very last day
  of the 15-business-day deadline (n.º 1 a)).
* `transfer_on_last_appeal_day`: art. 14 n.º 4 and n.º 5 end on the same business day, and absent a suspension
  decision (n.º 6) an appeal filed on time never stops the transfer to a school.
* `fifo_conserves`, `fifo_le_cap`, `fifo_deducts_min`: art. 4 deducts exactly min(profit, pending), the rest
  carries forward.
* `rights_at_floor`: under art. 9 n.º 7 the State gets credit × 1,1 rights per euro-cent (maximal dilution).
* `price_is_nominal_plus_premium`, `adjusted_reserve_ge`: art. 11 n.ºs 3–4 never issue below nominal value and
  the adjusted reserve can only exceed the art. 8 amount.
* `cap_floor`: with integer MWh the 35 % cap is ⌊0,35 · offered⌋.
* `qualification_timeline_ordered`, `reserve_change_after_publication`: the art. 14 timetable is consistent.

## Findings
None.

## Notes (not findings)
* Diretiva 6/2025 art. 18 n.º 6 refers to «n.º 10 do Artigo 15.º»; art. 15 has two paragraphs; the
  breach-supervision rule meant is art. 16 n.º 10. The reporting duty itself is unaffected.
* Diretiva 6/2025 art. 14 n.º 10 b) cites «n.º 4 do Artigo 14.º» from inside art. 14 (harmless).
* DL 70/2021 art. 14 n.º 3 d) says «protocolo de cooperação» for the art. 12 «protocolo de colaboração».
* DL 70/2021 art. 11 n.º 1 b) / n.º 3: for ensino individual the time to transmit the school's opinion to the
  DGEstE is not fixed; the 15-business-day DGEstE deadline runs from its registration there.
* Lei 61/2014 art. 11 n.º 2 cites only art. 9 n.ºs 4 and 5 for the price, not the n.º 7 floor; with the floor
  the price is then raised to the nominal value by n.º 3 anyway.
* Lei 23/2012 art. 7 n.º 4 and art. 10 are spent transitional rules (2012–2014); formalized as stated. This batch
  does not read the later text of CT art. 234 on the four holidays.
* Portaria 209/2017 art. 10: the access code (6 months) expires before the certificate leaves the requester's
  reserved area (1 year); third parties lose access first.

## Left out
Lists of contents with nothing to decide (art. 12 n.º 2 items as plain fields), DL 70/2021 art. 14 n.ºs 1–2
(tasks), Diretiva art. 15 n.º 1 list of published items, art. 16 n.ºs 1–4, 7–9 (contract nature, MIBEL
programming), Lei 61/2014 art. 4 n.º 7–8 (documentation), art. 9 n.º 2 (nature of rights), art. 11 n.º 6 a), c),
d) (documents).
-/

namespace Law.Acts.Varios.P1847

open Law Law.Prazos

/-! ## Shared time helpers -/

/-- One step back to the previous day of kind `c` (fuel `f`; with no fuel left, the previous day). -/
def prevC (c : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d - 1
  | f + 1, d => if c (d - 1) || d ≤ 1 then d - 1 else prevC c f (d - 1)

/-- The `k`-th day of kind `c` before `s` (`s` excluded). -/
def subC (c : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => prevC c W (subC c s k)

theorem prevC_lt (c : Nat → Bool) (f d : Nat) (h : 0 < d) : prevC c f d < d := by
  induction f generalizing d with
  | zero => simp [prevC]; omega
  | succ f ih =>
    simp only [prevC]; split
    · omega
    · rename_i hc
      have hd : 0 < d - 1 := by simp at hc; omega
      have := ih (d - 1) hd; omega

/-- Minutes since day 0. -/
def stamp (day hh mm : Nat) : Nat := day * 1440 + hh * 60 + mm

/-! ## DL 70/2021 -/

inductive Modality | domestico | individual
  deriving DecidableEq, Repr

inductive Authority | diretorEscola | diretorGeralEE | membroGoverno
  deriving DecidableEq, Repr

/-- Source: DL 70/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). School director: decide (domestic, 15 business days) or give an opinion (individual, 10 business days) from registration of the request. -/
def directorDays : Modality → Nat
  | .domestico => 15
  | .individual => 10

/-- Source: DL 70/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Last day for the director's act. -/
def directorDue (C : Cal) (m : Modality) (registered : Nat) : Nat := addC C.biz registered (directorDays m)

/-- Source: DL 70/2021 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Optional prior opinion of the pedagogical structures, due 5 business days after it is asked. -/
def pedagogicalOpinionDue (C : Cal) (asked : Nat) : Nat := addC C.biz asked 5

/-- Source: DL 70/2021 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Ensino individual: the DGEstE decides within 15 business days of registration of the school's opinion. -/
def dgesteDue (C : Cal) (opinionRegistered : Nat) : Nat := addC C.biz opinionRegistered 15

/-- Source: DL 70/2021 [decreto] art. 11 n.ºs 1, 3 (vigor 1900-01-01). Who decides the request. -/
def enrolmentDecider : Modality → Authority
  | .domestico => .diretorEscola
  | .individual => .diretorGeralEE

/-- Source: DL 70/2021 [decreto] art. 11 n.ºs 4, 9 (vigor 1900-01-01). Grant or refusal is notified within 10 business days of the decision. -/
def notificationDue (C : Cal) (decision : Nat) : Nat := addC C.biz decision 10

/-- Source: DL 70/2021 [decreto] art. 11 n.ºs 4 b), 10 (vigor 1900-01-01). The school where the request was filed is also notified only in ensino individual. -/
def schoolAlsoNotified : Modality → Bool
  | .domestico => false
  | .individual => true

/-- Source: DL 70/2021 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Enrolment is conditional and becomes effective only once the collaboration protocol is signed. -/
def enrolmentEffective (granted protocolSigned : Bool) : Bool := granted && protocolSigned

/-- Source: DL 70/2021 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Protocol proposal due 10 business days from the business day after notification; negotiation lasts at most 10 business days. -/
def protocolProposalDue (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- Source: DL 70/2021 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Negotiation ending on `finish` respects the 10-business-day limit. -/
def negotiationOnTime (C : Cal) (start finish : Nat) : Bool :=
  decide (start ≤ finish) && decide (finish ≤ addC C.biz start 10)

structure Application where
  modality : Modality
  tutorCanBePresent : Bool        -- n.º 8 a) i)
  tutorMeetsArt16 : Bool          -- n.º 8 a) ii) (art. 16 n.ºs 1-2 requirements, an input)
  tutorFamilyOrCohabitant : Bool  -- n.º 8 a) iii)
  hasArt9n2Elements : Bool        -- n.º 8 b)
  hasArt9n3Documents : Bool       -- n.º 8 c)

/-- Source: DL 70/2021 [decreto] art. 11 n.º 8 (vigor 1900-01-01). Listed refusal grounds (a) iii) only in ensino doméstico); `otherGround` covers «designadamente». -/
def mustRefuse (a : Application) (otherGround : Bool) : Bool :=
  !a.tutorCanBePresent || !a.tutorMeetsArt16 ||
  (a.modality == .domestico && !a.tutorFamilyOrCohabitant) ||
  !a.hasArt9n2Elements || !a.hasArt9n3Documents || otherGround

/-- Source: DL 70/2021 [decreto] art. 11 n.º 9 (vigor 1900-01-01). A refusal requires a prior hearing of the parent for at least 10 business days. -/
def refusalHearingOk (C : Cal) (hearingStart decision : Nat) : Bool :=
  decide (addC C.biz hearingStart 10 ≤ decision)

/-- Source: DL 70/2021 [decreto] art. 11 n.º 11 (vigor 1900-01-01). Hierarchical appeal against refusal: 10 business days from the next business day, to the minister (individual) or the DGEstE director-general (domestic). -/
def refusalAppealDue (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- Source: DL 70/2021 [decreto] art. 11 n.º 11 a), b) (vigor 1900-01-01). Addressee of the appeal. -/
def refusalAppealTo : Modality → Authority
  | .individual => .membroGoverno
  | .domestico => .diretorGeralEE

/-- Ensino doméstico: if the 5-business-day opinion is awaited before opening the hearing, a refusal can only be
decided on the last day of the 15-business-day deadline. -/
theorem domestic_refusal_no_slack (C : Cal) (r h dec : Nat)
    (hOpinion : pedagogicalOpinionDue C r ≤ h)
    (hHear : refusalHearingOk C h dec = true)
    (hDue : dec ≤ directorDue C .domestico r) :
    dec = directorDue C .domestico r := by
  simp [refusalHearingOk] at hHear
  have h1 : addC C.biz (addC C.biz r 5) 10 ≤ addC C.biz h 10 := addC_mono_s C.biz hOpinion 10
  have h2 : addC C.biz r 15 = addC C.biz (addC C.biz r 5) 10 := addC_add C.biz r 5 10
  simp [directorDue, directorDays, pedagogicalOpinionDue] at *
  omega

/-- Source: DL 70/2021 [decreto] art. 12 n.º 2 e) (vigor 1900-01-01). Parts of the curriculum may be taught in a foreign language of the national curriculum only if the tutor proves proficiency and the school has that offer (cumulative). -/
def bilingualAllowed (tutorProficiency schoolOffers : Bool) : Bool := tutorProficiency && schoolOffers

structure Protocol where
  inPersonSessions : Nat          -- n.º 2 d): sessions at the school at the end of the school year
  allOtherItems : Bool            -- n.º 2 a)-c), f)-j) present
  durationSchoolYears : Nat

/-- Source: DL 70/2021 [decreto] art. 12 n.ºs 1, 2 (vigor 2025-02-12). Protocol contents: at least one in-person end-of-year session and the other mandatory items; as a rule one school year (renewable by agreement, so other durations need `agreedOtherwise`). -/
def protocolValid (p : Protocol) (agreedOtherwise : Bool) : Bool :=
  decide (1 ≤ p.inPersonSessions) && p.allOtherItems && (p.durationSchoolYears == 1 || agreedOtherwise)

/-- Source: DL 70/2021 [decreto] art. 12 n.ºs 3, 5 (vigor 2025-02-12). A pupil using school spaces under the protocol is covered by school insurance when enrolled in a public-network school. -/
def schoolInsuranceCovers (usesSchoolSpaces publicSchool : Bool) : Bool := usesSchoolSpaces && publicSchool

structure RemoteRequest where
  exceptionalJustifiedProven : Bool   -- n.º 6
  byParent : Bool                     -- n.º 6
  reasonsStated : Bool                -- n.º 7 a)
  portfolioAttached : Bool            -- n.º 7 b)
  technicalMeansShown : Bool          -- n.º 7 c)
  addressedToDirector : Bool          -- n.º 7 d)

/-- Source: DL 70/2021 [decreto] art. 12 n.ºs 6, 7 (vigor 2025-02-12). The in-person session may be replaced by videoconference only on a complete request and the director's decision. -/
def remoteSessionAllowed (r : RemoteRequest) (directorGrants : Bool) : Bool :=
  r.exceptionalJustifiedProven && r.byParent && r.reasonsStated && r.portfolioAttached &&
  r.technicalMeansShown && r.addressedToDirector && directorGrants

/-- Source: DL 70/2021 [decreto] art. 12 n.º 8 (vigor 2025-02-12). Protocol and amendments are sent to the DGEstE for deposit within the 10 business days after signature. -/
def protocolDepositDue (C : Cal) (signed : Nat) : Nat := addC C.biz signed 10

structure CancellationFacts where
  protocolBreach : Bool
  breachNotImputableProven : Bool
  failedTwoConsecutiveBasicCycleEnd : Bool        -- g) ii)
  failedTwoConsecutiveSecondary : Bool            -- g) iii)

/-- Source: DL 70/2021 [decreto] art. 14 n.º 3 g) (vigor 1900-01-01). Grounds for cancelling the enrolment authorisation. -/
def cancellationGround (f : CancellationFacts) : Bool :=
  (f.protocolBreach && !f.breachNotImputableProven) ||
  f.failedTwoConsecutiveBasicCycleEnd || f.failedTwoConsecutiveSecondary

/-- Source: DL 70/2021 [decreto] art. 14 n.º 3 g), i) (vigor 1900-01-01). The director cancels (domestic) or proposes cancellation to the DGEstE director-general (individual), after a hearing of at least 10 business days. -/
def cancellationAuthority : Modality → Authority
  | .domestico => .diretorEscola
  | .individual => .diretorGeralEE

/-- Source: DL 70/2021 [decreto] art. 14 n.º 3 g) (vigor 1900-01-01). Cancellation is lawful only on a ground and after the ≥ 10-business-day hearing. -/
def cancellationLawful (C : Cal) (f : CancellationFacts) (hearingStart decision : Nat) : Bool :=
  cancellationGround f && decide (addC C.biz hearingStart 10 ≤ decision)

/-- Source: DL 70/2021 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Duty to move to a school takes effect from the 10th business day after notification. -/
def transferEffective (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- Source: DL 70/2021 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Appeal to the minister within 10 business days from the business day after notification. -/
def cancellationAppealDue (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- Source: DL 70/2021 [decreto] art. 14 n.º 6 (vigor 1900-01-01). The appeal suspends only if the appeal body finds irreparable harm to the pupil and no graver harm to the public interest. -/
def appealSuspends (irreparableHarm noGraverPublicHarm : Bool) : Bool := irreparableHarm && noGraverPublicHarm

/-- Source: DL 70/2021 [decreto] art. 14 n.ºs 4, 6 (vigor 1900-01-01). Whether the pupil must already attend a school on day `d`. -/
def mustAttendSchool (C : Cal) (notified d : Nat) (suspended : Bool) : Bool :=
  !suspended && decide (transferEffective C notified ≤ d)

/-- The appeal window closes on the day the transfer takes effect; without a suspension decision a timely appeal
never prevents the transfer. -/
theorem transfer_on_last_appeal_day (C : Cal) (n : Nat) (harm noGraver : Bool)
    (hNo : appealSuspends harm noGraver = false) :
    cancellationAppealDue C n = transferEffective C n ∧
    mustAttendSchool C n (transferEffective C n) (appealSuspends harm noGraver) = true := by
  refine ⟨rfl, ?_⟩
  simp [mustAttendSchool, hNo]

/-- Source: DL 70/2021 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The tutor's summary appraisal reaches the parent within 10 business days from the business day after the portfolio discussion. -/
def summaryAppraisalDue (C : Cal) (discussion : Nat) : Nat := addC C.biz discussion 10

/-! ## Diretiva 6/2025 (ERSE) anexo -/

/-- Source: Diretiva 6/2025 [anexo] art. 5 n.ºs 1, 2 (vigor 1900-01-01). Per auction and product, one entity (consolidated by ultimate beneficiary) acquires at most 35 % of the rights offered by the AUR. -/
def withinCap (acquired offered : Nat) : Bool := decide (100 * acquired ≤ 35 * offered)

/-- In whole units the cap is ⌊35 % of the offer⌋. -/
theorem cap_floor (a o : Nat) : withinCap a o = true ↔ a ≤ 35 * o / 100 := by
  simp [withinCap]; omega

/-- Source: Diretiva 6/2025 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Barred: overdue liabilities above 5 % of total individual liabilities, or network-use / global-management contract suspension pending. -/
def barredFromMechanism (overdue totalLiabilities : Nat) (suspensionProcess : Bool) : Bool :=
  decide (5 * totalLiabilities < 100 * overdue) || suspensionProcess

/-- Art. 3 n.º 1 letters of the participants named in art. 5. -/
inductive AgentKind | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Diretiva 6/2025 [anexo] art. 5 n.ºs 5, 6 (vigor 1900-01-01). Kinds b)-d) need prior qualification with OMIP; e) (OMIP negotiating members) are provisionally qualified. -/
def needsPriorQualification : AgentKind → Bool
  | .e => false
  | _ => true

/-- Source: Diretiva 6/2025 [anexo] art. 5 n.ºs 1, 4, 5, 6 (vigor 1900-01-01). May the agent take part (before the art. 14 homologation)? -/
def mayParticipate (k : AgentKind) (qualified : Bool) (overdue totalLiabilities : Nat) (suspension : Bool) : Bool :=
  !barredFromMechanism overdue totalLiabilities suspension && (!needsPriorQualification k || qualified)

/-- An offer block: quantity in kWh, price in thousandths of a euro per MWh. -/
structure Block where
  kWh : Nat
  priceMilliEur : Int

/-- Source: Diretiva 6/2025 [anexo] art. 7 n.ºs 2, 3 (vigor 1900-01-01). Per product at most 5 blocks; quantities in whole MWh, prices in euros per MWh with two decimals. -/
def offerValid (bs : List Block) : Bool :=
  decide (bs.length ≤ 5) && bs.all (fun b => b.kWh % 1000 == 0 && b.priceMilliEur % 10 == 0)

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Notice at least 8 days before the auction and 14 days before the first execution date. -/
def noticeTimely (published auction firstExecution : Nat) : Bool :=
  decide (published + 8 ≤ auction) && decide (published + 14 ≤ firstExecution)

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 4 (vigor 1900-01-01). OMIP publishes qualification and access procedures within two days of the notice. -/
def omipProceduresDue (published : Nat) : Nat := published + 2

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Qualification by 12h00 of the second business day before the auction, unless already an OMIP negotiating member. -/
def qualificationDeadline (C : Cal) (auction : Nat) : Nat := stamp (subC C.biz auction 2) 12 0

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Qualification at minute `t` is in time. -/
def qualifiedInTime (C : Cal) (auction t : Nat) (negotiatingMember : Bool) : Bool :=
  negotiatingMember || decide (t ≤ qualificationDeadline C auction)

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 6 (vigor 1900-01-01). OMIP sends the provisional list by 16h00 of the second business day before. -/
def provisionalListDeadline (C : Cal) (auction : Nat) : Nat := stamp (subC C.biz auction 2) 16 0

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.ºs 7, 8 (vigor 1900-01-01). ERSE homologates the definitive list and publishes the reserve price by 12h00 of the business day before. -/
def homologationDeadline (C : Cal) (auction : Nat) : Nat := stamp (subC C.biz auction 1) 12 0

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 9 (vigor 1900-01-01). Reserve-price changes up to 12 hours before the offer-submission deadline. -/
def reserveChangeDeadline (submissionDeadline : Nat) : Nat := submissionDeadline - 12 * 60

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 10 b) (vigor 1900-01-01). Non-AUR sellers send their firm order by 15h00 of the business day before. -/
def sellerOrderDeadline (C : Cal) (auction : Nat) : Nat := stamp (subC C.biz auction 1) 15 0

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 10 c) (vigor 1900-01-01). Buyers send their firm order at least one hour before the auction starts. -/
def buyerOrderDeadline (auctionStart : Nat) : Nat := auctionStart - 60

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 11 (vigor 1900-01-01). OMIP's phase rule is disclosed within two business days of the notice. -/
def phaseRuleDue (C : Cal) (published : Nat) : Nat := addC C.biz published 2

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.ºs 12, 13 (vigor 1900-01-01). All phases on the auction date; provisional results to ERSE by 18h00 of that date. -/
def provisionalResultsDeadline (auction : Nat) : Nat := stamp auction 18 0

/-- Source: Diretiva 6/2025 [anexo] art. 14 n.º 14 (vigor 1900-01-01). Results are valid once homologated by ERSE, at most 24 hours after the provisional results. -/
def resultsValid (communicated homologated : Nat) (homologatedFlag : Bool) : Bool :=
  homologatedFlag && decide (homologated ≤ communicated + 24 * 60)

/-- The art. 14 timetable is ordered: qualification < provisional list < homologation < seller orders. -/
theorem qualification_timeline_ordered (C : Cal) (auction : Nat) (h : 0 < subC C.biz auction 1) :
    qualificationDeadline C auction < provisionalListDeadline C auction ∧
    provisionalListDeadline C auction < homologationDeadline C auction ∧
    homologationDeadline C auction < sellerOrderDeadline C auction := by
  have hlt : subC C.biz auction 2 < subC C.biz auction 1 := prevC_lt C.biz W _ h
  simp only [qualificationDeadline, provisionalListDeadline, homologationDeadline, sellerOrderDeadline, stamp]
  omega

/-- The reserve price can never become frozen before it is due to be published: if offers are submitted on the
auction date (n.º 12), the n.º 9 change deadline is not earlier than the n.º 8 publication deadline. -/
theorem reserve_change_after_publication (C : Cal) (auction sub : Nat)
    (hBefore : subC C.biz auction 1 < auction) (hSub : auction * 1440 ≤ sub) :
    homologationDeadline C auction ≤ reserveChangeDeadline sub := by
  simp only [homologationDeadline, reserveChangeDeadline, stamp]
  have : (subC C.biz auction 1 + 1) * 1440 ≤ auction * 1440 := Nat.mul_le_mul_right _ hBefore
  omega

/-- Source: Diretiva 6/2025 [anexo] art. 15 n.º 2 (vigor 1900-01-01). ERSE publishes the results within two business days of the auction. -/
def resultsPublicationDue (C : Cal) (auction : Nat) : Nat := addC C.biz auction 2

/-- Source: Diretiva 6/2025 [anexo] art. 16 n.ºs 5, 9 (vigor 1900-01-01). Proof of advance settlement (executed bank transfer) for each delivery day by 18h00 of the fifth business day before it. -/
def settlementProofDeadline (C : Cal) (deliveryDay : Nat) : Nat := stamp (subC C.biz deliveryDay 5) 18 0

/-- Source: Diretiva 6/2025 [anexo] art. 16 n.ºs 6, 7 (vigor 1900-01-01). Without timely proof the bilateral right for that day ceases (the AUR places the quantity in the MIBEL daily market). -/
def bilateralDayKept (C : Cal) (deliveryDay proofAt : Nat) (proofSubmitted : Bool) : Bool :=
  proofSubmitted && decide (proofAt ≤ settlementProofDeadline C deliveryDay)

/-- Source: Diretiva 6/2025 [anexo] art. 16 n.º 10 (vigor 1900-01-01). More than five accumulated breaches during the contract end the right to contract bilaterally with the AUR. -/
def losesBilateralRight (breaches : Nat) : Bool := decide (5 < breaches)

inductive Payer | adjudicatario | aur
  deriving DecidableEq, Repr

inductive AuctionCost | tradingCommission | fixedCost
  deriving DecidableEq, Repr

/-- Source: Diretiva 6/2025 [anexo] art. 17 n.ºs 1, 2 (vigor 1900-01-01). Trading commissions on the awarded volume: the awardee, whatever the contracting modality; fixed costs (only those accepted by ERSE): the AUR. -/
def costPayer : AuctionCost → Payer
  | .tradingCommission => .adjudicatario
  | .fixedCost => .aur

/-- Source: Diretiva 6/2025 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The AUR owes OMIP a fixed cost only if ERSE accepted it. -/
def aurOwesFixedCost (acceptedByErse : Bool) : Bool := acceptedByErse

/-- Source: Diretiva 6/2025 [anexo] art. 17 n.º 3 (vigor 1900-01-01). OMIP's cost proposal to ERSE within 30 days of the publication of the rules. -/
def costProposalDue (rulesPublished : Date) : Date := rulesPublished.addDays 30

/-- Source: Diretiva 6/2025 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Settlement details for deliveries in month `m` of year `y` reach ERSE by the 10th business day of the next month. -/
def settlementReportDue (C : Cal) (y m : Nat) : Nat :=
  let first : Date := if m = 12 then ⟨y + 1, 1, 1⟩ else ⟨y, m + 1, 1⟩
  addC C.biz (first.toDays - 1) 10

/-- Source: Diretiva 6/2025 [anexo] art. 18 n.º 7 (vigor 1900-01-01). The indicative annual programme for year `forYear` may be published until 15 December of the preceding year. -/
def annualProgrammeTimely (published : Date) (forYear : Nat) : Bool :=
  published.y + 1 == forYear && decide (published ≤ ⟨published.y, 12, 15⟩)

/-! ## Lei 23/2012 -/

inductive SuspendedTopic
  | overtimeAboveCode        -- a) overtime pay increments above the Labour Code
  | holidayWorkPay           -- b) pay / compensatory rest for normal work on a holiday
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 23/2012 [corpo] art. 7 n.º 4 (vigor 2014-08-01). IRCT provisions and contract clauses in force before 2012-08-01 on a) or b) (b) only where the firm need not close that day) are suspended until 2014-12-31. -/
def clauseSuspended (inForceFrom : Date) (topic : SuspendedTopic) (firmMustClose : Bool) (d : Date) : Bool :=
  decide (inForceFrom < ⟨2012, 8, 1⟩) && decide (d ≤ ⟨2014, 12, 31⟩) &&
  (match topic with
   | .overtimeAboveCode => true
   | .holidayWorkPay => !firmMustClose
   | .other => false)

inductive Holiday | corpoDeDeus | cincoOutubro | umNovembro | umDezembro | otherHoliday
  deriving DecidableEq, Repr

/-- Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01). The elimination of Corpo de Deus, 5 October, 1 November and 1 December has effect from 2013-01-01 (as enacted by this law). -/
def eliminatedByLei23 (h : Holiday) (d : Date) : Bool :=
  h != .otherHoliday && decide ((⟨2013, 1, 1⟩ : Date) ≤ d)

/-- Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01). Mandatory reassessment within five years of 2013-01-01 (read: by 2018-01-01). -/
def reassessmentInTime (d : Date) : Bool := decide (d ≤ ⟨2018, 1, 1⟩)

/-- Source: Lei 23/2012 [corpo] art. 10 n.º 2 (vigor 2013-10-01). Employers inform workers of 2013 closures (CT art. 242 n.º 2 b)) by 2012-12-15. -/
def closureInfoInTime (informed : Date) : Bool := decide (informed ≤ ⟨2012, 12, 15⟩)

/-! ## Lei 61/2014 anexo -/

structure AdhesionResolution where
  alterationMajorityMet : Bool    -- majority required to amend the articles of association
  decidesAdhesion : Bool          -- n.º 1 a)
  createsSpecialReserve : Bool    -- n.º 1 b)
  capitalReductionUsed : Bool
  reductionStrictlyNecessary : Bool
  soleIncorporationPurpose : Bool -- n.º 1 c)
  boardReportAvailable : Bool     -- n.º 2

/-- Source: Lei 61/2014 [anexo] art. 3 n.ºs 1, 2 (vigor 1900-01-01). Valid adhesion: amendment majority, contents a)-c), prior capital reduction only if strictly necessary, board report made available. -/
def adhesionValid (r : AdhesionResolution) : Bool :=
  r.alterationMajorityMet && r.decidesAdhesion && r.createsSpecialReserve &&
  (!r.capitalReductionUsed || r.reductionStrictlyNecessary) && r.soleIncorporationPurpose && r.boardReportAvailable

/-- Source: Lei 61/2014 [anexo] art. 3 n.º 3 (vigor 1900-01-01). Approving the reserve also approves issuing the conversion rights and the capital increase. -/
def rightsAndIncreaseApproved (r : AdhesionResolution) : Bool := adhesionValid r

/-- Source: Lei 61/2014 [anexo] art. 4 n.ºs 1, 2, 5 (vigor 2016-08-20). Deduct pending amounts (oldest vintage first) up to `cap`; returns (remaining vintages, amount deducted). -/
def deductFIFO : List Int → Int → List Int × Int
  | [], _ => ([], 0)
  | x :: xs, cap =>
    if cap ≤ 0 then (x :: xs, 0)
    else if x ≤ cap then
      let r := deductFIFO xs (cap - x)
      (r.1, x + r.2)
    else ((x - cap) :: xs, cap)

/-- Source: Lei 61/2014 [anexo] art. 4 n.º 1 (vigor 2016-08-20). The cap is the period's taxable profit before these deductions (none if it is not positive). -/
def deductionCap (taxableProfitBefore : Int) : Int := max taxableProfitBefore 0

/-- Source: Lei 61/2014 [anexo] art. 4 n.ºs 1, 2, 5 (vigor 2016-08-20). Deduction for a period. -/
def periodDeduction (pending : List Int) (taxableProfitBefore : Int) : List Int × Int :=
  deductFIFO pending (deductionCap taxableProfitBefore)

def sumL : List Int → Int
  | [] => 0
  | x :: xs => x + sumL xs

theorem sumL_nonneg (xs : List Int) (h : ∀ x ∈ xs, 0 ≤ x) : 0 ≤ sumL xs := by
  induction xs with
  | nil => simp [sumL]
  | cons x xs ih =>
    simp [sumL]
    have := h x (by simp); have := ih (fun y hy => h y (by simp [hy])); omega

/-- Nothing is lost: deducted + carried forward = pending. -/
theorem fifo_conserves (xs : List Int) (cap : Int) :
    (deductFIFO xs cap).2 + sumL (deductFIFO xs cap).1 = sumL xs := by
  induction xs generalizing cap with
  | nil => simp [deductFIFO, sumL]
  | cons x xs ih =>
    simp only [deductFIFO]
    split
    · simp [sumL]
    · split
      · have := ih (cap - x); simp [sumL]; omega
      · simp [sumL]; omega

/-- The deduction never exceeds the cap. -/
theorem fifo_le_cap (xs : List Int) (cap : Int) (hc : 0 ≤ cap) : (deductFIFO xs cap).2 ≤ cap := by
  induction xs generalizing cap with
  | nil => simp [deductFIFO]; omega
  | cons x xs ih =>
    simp only [deductFIFO]
    split
    · simp; omega
    · split
      · have := ih (cap - x) (by omega); simp; omega
      · simp

/-- With non-negative vintages the deduction is exactly min(cap, total pending). -/
theorem fifo_deducts_min (xs : List Int) (cap : Int) (hc : 0 ≤ cap) (h : ∀ x ∈ xs, 0 ≤ x) :
    (deductFIFO xs cap).2 = min cap (sumL xs) := by
  induction xs generalizing cap with
  | nil => simp [deductFIFO, sumL]; omega
  | cons x xs ih =>
    have hx := h x (by simp)
    have hxs : ∀ y ∈ xs, 0 ≤ y := fun y hy => h y (by simp [hy])
    have hs := sumL_nonneg xs hxs
    simp only [deductFIFO, sumL]
    split
    · simp; omega
    · split
      · have := ih (cap - x) (by omega) hxs; simp; omega
      · simp; omega

structure CreditFacts where
  art28B1c : Bool                 -- impairment under CIRC art. 28.º-B n.º 1 c)
  debtorHoldingMilli : Rate       -- debtor's holding in the taxpayer (art. 69 n.º 6 CIRC), milli-percent
  debtorBodyMember : Bool
  normalActivity : Bool
  participatedHoldingMilli : Rate -- taxpayer's holding in the debtor, milli-percent
  specialRelation : Bool          -- CIRC art. 63 n.º 4 a)-g)
  dtaAfterAcquisition : Bool      -- DTA recognised after acquiring the holding / the special relation

/-- Source: Lei 61/2014 [anexo] art. 4 n.ºs 3, 4 (vigor 2016-08-20). Credits excluded from the regime: debtors holding more than 2 % or body members, abnormal activity, CIRC 28.º-B n.º 1 c); participations above 10 % or special relations with DTA recognised afterwards. -/
def creditExcluded (f : CreditFacts) : Bool :=
  f.art28B1c || decide (2000 < f.debtorHoldingMilli) || f.debtorBodyMember || !f.normalActivity ||
  ((decide (10000 < f.participatedHoldingMilli) || f.specialRelation) && f.dtaAfterAcquisition)

/-- Source: Lei 61/2014 [anexo] art. 4 n.º 6 (vigor 2016-08-20). Undeducted amounts of merged companies pass to the beneficiary only in a merger under the CIRC art. 74 regime. -/
def carriedInMerger (art74Regime : Bool) (undeducted : Int) : Int := if art74Regime then undeducted else 0

/-- Source: Lei 61/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Special reserve = tax credit (art. 6) + 10 %, in units of 10⁻⁵ cent (before the art. 11 n.º 3 adjustment). -/
def specialReserve (taxCredit : Cents) : Int := scaled taxCredit 110000

/-- Source: Lei 61/2014 [anexo] art. 9 n.ºs 5, 6, 7 (vigor 1900-01-01). Unlisted taxpayer: (equity incl. capital, premiums, reserves, retained earnings − credit·1,1) / (shares − own shares), floored at 0,01 € when null or negative; 10⁻⁵ cent per share, floor division. -/
def bookReferenceValue (equity : Cents) (taxCredit : Cents) (shares ownShares : Nat) : Int :=
  let num := equity * 100000 - specialReserve taxCredit
  if num ≤ 0 then 100000 else num / ((shares - ownShares : Nat) : Int)

/-- Source: Lei 61/2014 [anexo] art. 9 n.ºs 4, 5 (vigor 1900-01-01). Reference value: VWAP between the proposal and the approval of accounts (listed) or adjusted book value (others). -/
def referenceValue (listed : Bool) (vwap : Int) (equity taxCredit : Cents) (shares ownShares : Nat) : Int :=
  if listed then vwap else bookReferenceValue equity taxCredit shares ownShares

/-- Source: Lei 61/2014 [anexo] art. 9 n.ºs 1, 3 (vigor 1900-01-01). Number of conversion rights issued to the State = reserve / reference value (floor; no rounding stated). -/
def conversionRights (taxCredit : Cents) (ref : Int) : Int := specialReserve taxCredit / ref

/-- When the adjusted book value is null or negative the State receives credit × 1,1 rights per cent of credit:
e.g. a 1 000 000 € credit gives 110 000 000 rights. -/
theorem rights_at_floor (equity taxCredit : Cents) (shares own : Nat)
    (h : equity * 100000 - specialReserve taxCredit ≤ 0) :
    conversionRights taxCredit (bookReferenceValue equity taxCredit shares own) = taxCredit * 11 / 10 := by
  simp only [conversionRights, bookReferenceValue, specialReserve, scaled] at h ⊢
  rw [if_pos h]
  omega

/-- Source: Lei 61/2014 [anexo] art. 11 n.ºs 2, 3 (vigor 2019-09-05). Subscription price: the reference value, raised to the nominal value when below it. -/
def subscriptionPrice (ref nominal : Int) : Int := if ref < nominal then nominal else ref

/-- Source: Lei 61/2014 [anexo] art. 11 n.º 4 (vigor 2019-09-05). Premium per share when the price exceeds the nominal value (to a reserve under the legal-reserve regime). -/
def premiumPerShare (ref nominal : Int) : Int := if nominal < ref then ref - nominal else 0

/-- Source: Lei 61/2014 [anexo] art. 11 n.º 3 (vigor 2019-09-05). Reserve adjusted to credit·1,1 × nominal / reference value when the reference value is below the nominal value (floor). -/
def adjustedReserve (taxCredit : Cents) (ref nominal : Int) : Int :=
  if ref < nominal then specialReserve taxCredit * nominal / ref else specialReserve taxCredit

/-- Shares are never issued below nominal value, and price = nominal + premium in every case. -/
theorem price_is_nominal_plus_premium (ref nominal : Int) :
    nominal ≤ subscriptionPrice ref nominal ∧
    subscriptionPrice ref nominal = nominal + premiumPerShare ref nominal := by
  simp only [subscriptionPrice, premiumPerShare]
  by_cases h1 : ref < nominal <;> by_cases h2 : nominal < ref <;> simp [h1, h2] <;> omega

/-- The art. 11 n.º 3 adjustment only increases the reserve above the art. 8 amount. -/
theorem adjusted_reserve_ge (taxCredit : Cents) (ref nominal : Int) (hc : 0 ≤ taxCredit) (hr : 0 < ref) :
    specialReserve taxCredit ≤ adjustedReserve taxCredit ref nominal := by
  unfold adjustedReserve
  split
  · rename_i hlt
    rw [Int.le_ediv_iff_mul_le hr]
    have h0 : 0 ≤ specialReserve taxCredit := by
      unfold Cents at hc; simp only [specialReserve, scaled]; omega
    exact Int.mul_le_mul_of_nonneg_left (by omega) h0
  · exact Int.le_refl _

/-- Source: Lei 61/2014 [anexo] art. 11 n.º 5 (vigor 2019-09-05). The exercise period may not exceed three years from the AT confirmation of the conversion. -/
def exercisePeriodLawful (confirmation periodEnd : Date) : Bool :=
  decide (periodEnd ≤ addMonths confirmation 36)

/-- Source: Lei 61/2014 [anexo] art. 11 n.º 6 b) (vigor 2019-09-05); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The balance filed with the registration request must have
a reference date less than six months before the request. -/
def balanceRecentEnough (balanceDate request : Date) : Bool :=
  decide (mesesAntes request 6 < balanceDate) && decide (balanceDate ≤ request)

/-- Request of 28 February 2027: a balance of 31 August is less than six months old, one of the
28th is not. -/
example :
    balanceRecentEnough ⟨2026, 8, 31⟩ ⟨2027, 2, 28⟩ = true ∧
    balanceRecentEnough ⟨2026, 8, 28⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- A conversion request belongs in the semi-annual report if received «nos últimos dez anos», the
corresponding day included.

Source: Lei 61/2014 [anexo] art. 15 n.º 1 (vigor 2019-09-05);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def inReportWindow (request report : Date) : Bool :=
  decide (mesesAntes report 120 ≤ request) && decide (request ≤ report)

/-- Report of 30 June 2026: the ten years start on 30 June 2016. -/
example :
    inReportWindow ⟨2016, 6, 30⟩ ⟨2026, 6, 30⟩ = true ∧
    inReportWindow ⟨2016, 6, 29⟩ ⟨2026, 6, 30⟩ = false := by decide

/-- Source: Lei 61/2014 [anexo] art. 15 n.º 2 (vigor 2019-09-05). The report remains due while eligible DTAs remain on the balance sheets of financial institutions. -/
def reportStillDue (eligibleDtaRemain : Bool) : Bool := eligibleDtaRemain

/-! ## Portaria 209/2017 -/

/-- Source: Portaria 209/2017 [corpo] art. 5 n.º 2 (vigor 2018-09-30). Access code issued by a court office after in-person identity check is valid for 4 hours (minutes). -/
def courtAccessCodeValid (identityChecked : Bool) (issuedMin nowMin : Nat) : Bool :=
  identityChecked && decide (issuedMin ≤ nowMin) && decide (nowMin < issuedMin + 4 * 60)

/-- Source: Portaria 209/2017 [corpo] art. 7 n.º 2 (vigor 2018-09-30). Automatic issue when CPC art. 170 n.º 1 allows issue without prior order and the information is in the system. -/
def automaticIssue (noPriorOrderNeeded infoInSystem : Bool) : Bool := noPriorOrderNeeded && infoInSystem

/-- Source: Portaria 209/2017 [corpo] art. 7 n.ºs 3, 4 (vigor 2018-09-30). After the payment reference is sent, the court fee is paid within 10 days; the certificate is issued once paid. -/
def certificateIssued (approved : Bool) (referenceSent : Nat) (paidOn : Option Nat) : Bool :=
  approved && match paidOn with
    | some p => decide (referenceSent ≤ p) && decide (p ≤ referenceSent + 10)
    | none => false

/-- Source: Portaria 209/2017 [corpo] art. 9 n.º 1 (vigor 2023-11-15). Size cap: 20 MB (bytes, 1 MB = 10⁶). -/
def sizeCap : Nat := 20 * 1000000

/-- Source: Portaria 209/2017 [corpo] art. 9 n.ºs 1, 2 (vigor 2023-11-15). Allowed size: total ≤ 20 MB, or a certificate made of one single piece that alone exceeds 20 MB. -/
def sizeAllowed (pieces : List Nat) : Bool :=
  decide (pieces.foldl (· + ·) 0 ≤ sizeCap) ||
  (match pieces with
   | [p] => decide (sizeCap < p)
   | _ => false)

/-- Other reading of art. 9 n.º 2: some piece alone exceeds 20 MB, other pieces allowed. -/
def sizeAllowedR2 (pieces : List Nat) : Bool :=
  decide (pieces.foldl (· + ·) 0 ≤ sizeCap) || pieces.any (fun p => decide (sizeCap < p))

/-- The readings differ when an oversized piece comes with others (a 25 MB piece plus a 1 MB piece). -/
theorem size_readings_differ :
    sizeAllowed [25000000, 1000000] = false ∧ sizeAllowedR2 [25000000, 1000000] = true := by decide

/-- Source: Portaria 209/2017 [corpo] art. 10 n.º 1 (vigor 2018-09-30). The certificate stays in the requester's reserved area for one year. -/
def inReservedArea (made d : Date) : Bool := decide (made ≤ d) && decide (d < addMonths made 12)

/-- Source: Portaria 209/2017 [corpo] art. 10 n.ºs 2, 3 (vigor 2018-09-30). The access code works for six months after issue or after refusal. -/
def accessCodeValid (issuedOrRefused d : Date) : Bool :=
  decide (issuedOrRefused ≤ d) && decide (d < addMonths issuedOrRefused 6)

/-- Source: Portaria 209/2017 [corpo] art. 10 n.ºs 2, 4 (vigor 2018-09-30). Anyone holding the code can consult an issued certificate while the code is valid; giving the code replaces delivery. -/
def thirdPartyCanConsult (issued d : Date) (hasCode : Bool) : Bool := hasCode && accessCodeValid issued d

end Law.Acts.Varios.P1847
