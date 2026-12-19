import Law.Common

/-!
# Varios batch 2038: DL 65/2019 (recovery of frozen service time), DL 129/2019 (gas appliances: IPQ,
# notification, coimas), DL 19/2021 (INA, I. P.), DL 34-B/2021 (SIRESP transitional model), DL 114-E/2023,
# DL 119/2023 (BPF / SOFID), DL 70/2023 (Baixo Cávado waste system), DL 31/2023 (CSTAF), DR 8/1994 and
# DR 26/1995 (natural parks' comissão directiva)

## Articles formalized
* DL 65/2019 art. 3 (proportional counting for partial freezing, for a changed escalão, and no counting after a
  promotion after 2018-01-01) and art. 5 (option of DL 36/2019 teachers for the art. 2 n.º 2 phasing, by 2019-06-30).
* DL 129/2019 art. 3 b) (six months to communicate gas changes), art. 4 (only accredited bodies notified; two weeks
  without objection; duty to restrict/suspend/withdraw), art. 7 n.º 2 (five days to ask IPAC), art. 16 (60/10/20/10
  split of coimas; regional coimas are regional revenue).
* DL 19/2021 art. 6 (installation committee: 30 days, at most one year, end of functions), anexo art. 7 (board: three
  members, five-year mandate renewable once, TRU levels 97/83 or option for the origin pay), anexo art. 10 (strategic
  council: composition, cooptation, absolute majority of those present), anexo art. 11 (absolute majority of members).
* DL 34-B/2021 art. 3 (allocation of SIRESP tasks between SIRESP, S. A. and SGMAI; 18-month procurement window).
* DL 114-E/2023 art. 3 (180 days to request revision; no retroactive payment).
* DL 119/2023 art. 3 (order of steps before the transfer of SOFID; 90 days for the strategic plan) and art. 4
  (art. 2 accumulation allowed until 2026-12-31).
* DL 70/2023 art. 2 (concession extended to 2026-12-31) and art. 3 (extinction on 2027-01-01, 30-day window to name
  the intermunicipal entity, fallback to the municipalities, retention by a delegatária, compensation of n.º 7).
* DL 31/2023 art. 16 (transfer on the same career/category/position; three years to adapt the services).
* DR 8/1994 art. 5 and DR 26/1995 art. 5 (three-member comissão directiva, 60 days for the vogal, three-year
  mandate, monthly meetings, casting vote).

## Modelling choices and readings
* Deadlines "no prazo de N dias após X": X is not counted, last day = X + N. Month and year periods end on the day
  with the same number (`addMonths`, clamped to the month's last day).
* DL 65/2019 art. 3: the proportional credit is `70 % × module × frozen / frozenPeriod`, where `frozenPeriod` is the
  days from 2011-01-01 to 2017-12-31; floor division (the statute states no rounding). "após o dia 1 de janeiro de
  2018" is strict.
* DL 129/2019 art. 4 n.º 6: "nas duas semanas seguintes à notificação" = days 1..14 after notification; the body
  may act from day 15 if no objection was raised in that window.
* DL 129/2019 art. 16: shares are exact (`scaled`, 10⁻⁵ cent); no rounding stated.
* DL 19/2021 anexo art. 10 n.º 7 "maioria absoluta dos votos dos membros presentes" = `2 * yes > present`; art. 11
  n.º 1 a), b) "maioria absoluta dos seus membros" = `2 * yes > members`. Cooptation (n.º 3 f)) is voted by the 14
  members of a) to e); the proposal needs at least one third of them (`3 * subscribers ≥ 14`, i.e. 5).
* DL 34-B/2021 art. 3 n.º 2: 18 months from 2021-06-30 ends on 2022-12-30.
* DL 114-E/2023: entry into force the day after publication (art. 5 n.º 1); publication 2023-12-07 (DR header).
* DL 70/2023 art. 3 n.º 4: "Nos 30 dias que antecedem o termo do prazo previsto no n.º 1" = 2026-12-02..2026-12-31.
* DR 8/1994 entry into force the day after publication (art. 7; publication 1994-03-11). DR 26/1995 has no
  entry-into-force article in the DB, so its entry date is a parameter.

## Findings
None.

## Notes (not findings)
* DL 65/2019 art. 3 n.º 3 read literally removes the whole art. 2 credit, including the thirds already reflected on
  1 June 2019/2020 before a later promotion (`promotion_erases_phased_credit`), and a promotion on 2018-01-02 loses
  everything while one on 2018-01-01 loses nothing (`promotion_cliff`). This is a policy choice stated in the text.
* DL 70/2023 art. 3 n.º 7 ("Caso não seja designada entidade gestora delegatária nos termos do n.º 3"): if the
  concessionaire is designated but its shareholder structure fails n.º 3, the assets transfer (n.º 3 not met) and,
  reading n.º 7 as "not designated" only, no compensation is due; reading "nos termos do n.º 3" as including the
  shareholder condition, compensation is due (`compensation_readings_differ`). Both readings are coherent.
* DL 19/2021 anexo art. 10 n.º 3 says "número variável de membros" but lists fixed numbers (16 in all).
* DR 8/1994 and DR 26/1995 art. 5: with all three members voting yes/no the casting vote can never be used
  (`casting_vote_needs_abstention`).

## Left out
DL 129/2019 art. 4 n.º 1-4, 7, 8, 10 (competence and procedure only); DL 34-B/2021 art. 3 n.º 3-5; DL 119/2023
art. 3 n.º 1 and 3 content of audits and plans; DL 70/2023 art. 3 n.º 5-6 (vistoria and list of what transfers);
DL 19/2021 anexo art. 7 n.º 3, 4, 8 and art. 11 c)-n), n.º 2 (judgment and competences).
-/

namespace Law.Acts.Varios.P2038

open Law

/-- Add `k` calendar months, ending on the same day number (clamped to the month's last day). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Inclusive date window check. -/
def within (a d b : Date) : Bool := decide (a ≤ d) && decide (d ≤ b)

/-! ## DL 65/2019 -/

/-- Source: DL 65/2019 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 70 % of the standard time module is counted (milli-percent). -/
def countedShare : Rate := 70000

/-- Days of the frozen period 2011-01-01 .. 2017-12-31 (the "sete anos" of art. 3 n.º 1). -/
def frozenPeriodDays : Nat := Date.toDays ⟨2018, 1, 1⟩ - Date.toDays ⟨2011, 1, 1⟩

/-- Source: DL 65/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A promotion strictly after 2018-01-01 removes the art. 2 counting. -/
def promotionBars (promotion : Option Date) : Bool :=
  match promotion with
  | some p => decide (Date.mk 2018 1 1 < p)
  | none => false

/-- Source: DL 65/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Days counted: 70 % of the module, proportional to
the frozen days (n.º 1: days frozen since starting functions; n.º 2: days frozen in the current escalão), zero
under n.º 3. -/
def creditedDays (moduleDays frozenDays : Nat) (promotion : Option Date) : Nat :=
  if promotionBars promotion then 0
  else moduleDays * 70 * (min frozenDays frozenPeriodDays) / (100 * frozenPeriodDays)

/-- Source: DL 65/2019 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Thirds of the credit reflected by date `d` (1 June 2019, 2020, 2021). -/
def thirdsReflected (d : Date) : Nat :=
  (if decide (Date.mk 2019 6 1 ≤ d) then 1 else 0) + (if decide (Date.mk 2020 6 1 ≤ d) then 1 else 0)
    + (if decide (Date.mk 2021 6 1 ≤ d) then 1 else 0)

/-- Source: DL 65/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Credit reflected at `d`, as thirds of `creditedDays`. -/
def reflectedAt (moduleDays frozenDays : Nat) (promotion : Option Date) (d : Date) : Nat :=
  creditedDays moduleDays frozenDays promotion * thirdsReflected d / 3

/-- Source: DL 65/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Option deadline. -/
def optionDeadline : Date := ⟨2019, 6, 30⟩

/-- Source: DL 65/2019 [decreto] art. 5 n.º 1 (vigor 1900-01-01). A DL 36/2019 teacher gets the art. 2 n.º 2
phasing only by own option, requested by 2019-06-30. -/
def teacherGetsPhasing (coveredByDL36 : Bool) (request : Option Date) : Bool :=
  coveredByDL36 && match request with
    | some r => decide (r ≤ optionDeadline)
    | none => false

theorem credit_le_full (m f : Nat) (p : Option Date) :
    creditedDays m f p ≤ m * 70 / 100 := by
  unfold creditedDays
  split
  · exact Nat.zero_le _
  · have hp : 0 < frozenPeriodDays := by decide
    have hmin : min f frozenPeriodDays ≤ frozenPeriodDays := Nat.min_le_right _ _
    rw [Nat.le_div_iff_mul_le (by decide)]
    rw [Nat.mul_comm 100 frozenPeriodDays, ← Nat.div_div_eq_div_mul]
    have h1 : m * 70 * min f frozenPeriodDays / frozenPeriodDays ≤ m * 70 := by
      apply Nat.div_le_of_le_mul
      rw [Nat.mul_comm frozenPeriodDays]
      exact Nat.mul_le_mul_left _ hmin
    have h2 := Nat.div_mul_le_self (m * 70 * min f frozenPeriodDays / frozenPeriodDays) 100
    omega

/-- A promotion on 2018-01-02 loses the whole credit; one on 2018-01-01 keeps it. -/
theorem promotion_cliff :
    creditedDays 1460 frozenPeriodDays (some ⟨2018, 1, 2⟩) = 0 ∧
    creditedDays 1460 frozenPeriodDays (some ⟨2018, 1, 1⟩) = 1022 := by decide

/-- Literal n.º 3: a promotion in 2021 also removes the thirds already reflected in 2019 and 2020. -/
theorem promotion_erases_phased_credit :
    reflectedAt 1460 frozenPeriodDays none ⟨2020, 6, 1⟩ = 681 ∧
    reflectedAt 1460 frozenPeriodDays (some ⟨2021, 1, 15⟩) ⟨2020, 6, 1⟩ = 0 := by decide

/-! ## DL 129/2019 -/

/-- Source: DL 129/2019 [corpo] art. 3 b) (vigor 1900-01-01). Last day to communicate gas types/pressure changes: six months after their announcement. -/
def gasChangeDeadline (announced : Date) : Date := addMonths announced 6

/-- Source: DL 129/2019 [corpo] art. 4 n.º 5 (vigor 1900-01-01). IPQ may notify only a body accredited under art. 5 n.º 2. -/
def mayNotify (accredited : Bool) : Bool := accredited

/-- Source: DL 129/2019 [corpo] art. 4 n.º 6 (vigor 1900-01-01). A notified body may act on `d` only after the two
weeks following notification have elapsed with no objection from the Commission or another Member State. -/
def mayActAsNotified (notified d : Date) (objection : Option Date) : Bool :=
  let windowEnd := notified.addDays 14
  let objected := match objection with
    | some o => decide (notified < o) && decide (o ≤ windowEnd)
    | none => false
  decide (windowEnd < d) && !objected

inductive NotificationAction | none | restrictSuspendOrWithdraw
  deriving DecidableEq, Repr

/-- Source: DL 129/2019 [corpo] art. 4 n.º 9 (vigor 1900-01-01). Informed by IPAC of non-compliance with art. 23 of
the Regulation or of breach of duties, IPQ must restrict, suspend or withdraw (which one is judgment) and inform the
Commission and Member States. -/
def notificationAction (ipacReportsNonCompliance : Bool) : NotificationAction :=
  if ipacReportsNonCompliance then .restrictSuspendOrWithdraw else .none

/-- Source: DL 129/2019 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Last day for IPQ to ask IPAC for the accreditation certificate: five days after submission. -/
def ipacRequestDeadline (submitted : Date) : Date := submitted.addDays 5

inductive CoimaRecipient | estado | autuante | asae | ipq | regiaoAutonoma
  deriving DecidableEq, Repr

/-- Source: DL 129/2019 [corpo] art. 16 (vigor 1900-01-01). Share of coima proceeds (milli-percent): 60/10/20/10
for coimas applied nationally (n.º 1); 100 % to the Autonomous Region for those it applies (n.º 2). -/
def coimaShare (appliedByRegion : Bool) : CoimaRecipient → Rate
  | .estado => if appliedByRegion then 0 else 60000
  | .autuante => if appliedByRegion then 0 else 10000
  | .asae => if appliedByRegion then 0 else 20000
  | .ipq => if appliedByRegion then 0 else 10000
  | .regiaoAutonoma => if appliedByRegion then 100000 else 0

/-- Exact amount (10⁻⁵ cent) going to a recipient. -/
def coimaAmount (appliedByRegion : Bool) (proceeds : Cents) (r : CoimaRecipient) : Int :=
  scaled proceeds (coimaShare appliedByRegion r)

theorem coima_shares_sum (reg : Bool) :
    coimaShare reg .estado + coimaShare reg .autuante + coimaShare reg .asae + coimaShare reg .ipq
      + coimaShare reg .regiaoAutonoma = 100000 := by
  cases reg <;> decide

/-! ## DL 19/2021 -/

/-- Publication of DL 19/2021 (DR header: 2021-03-15). -/
def dl19Publication : Date := ⟨2021, 3, 15⟩

/-- Source: DL 19/2021 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The installation committee must be appointed within 30 days after publication. -/
def committeeAppointmentDeadline : Date := dl19Publication.addDays 30

/-- Source: DL 19/2021 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The committee may be appointed for at most one year (term in months ≤ 12). -/
def committeeTermValid (appointed : Date) (termMonths : Nat) : Bool :=
  decide (appointed ≤ committeeAppointmentDeadline) && decide (termMonths ≤ 12)

/-- Source: DL 19/2021 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The committee is in office on `d` until its term
ends, the board takes office (n.º 3), or the despacho confirming it turns it into the board (n.º 4). -/
def committeeInOffice (appointed : Date) (termMonths : Nat) (boardTookOffice confirmationDespacho : Option Date)
    (d : Date) : Bool :=
  let before (e : Option Date) := match e with | some x => decide (d < x) | none => true
  decide (appointed ≤ d) && decide (d < addMonths appointed termMonths) && before boardTookOffice
    && before confirmationDespacho

/-- Source: DL 19/2021 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Five-year mandate, renewable only once: a new mandate is possible only after fewer than two. -/
def mayStartBoardMandate (mandatesServed : Nat) : Bool := decide (mandatesServed < 2)

/-- Source: DL 19/2021 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Mandate length in years. -/
def boardMandateYears : Nat := 5

theorem board_max_tenure (n : Nat) (h : ∀ k, k < n → mayStartBoardMandate k = true) :
    n * boardMandateYears ≤ 10 := by
  have : ¬ (2 < n) := fun hn => by have := h 2 hn; simp [mayStartBoardMandate] at this
  unfold boardMandateYears; omega

inductive BoardRole | presidente | vogal
  deriving DecidableEq, Repr

inductive BoardPay | truLevel (n : Nat) | originPay
  deriving DecidableEq, Repr

/-- Source: DL 19/2021 [anexo] art. 7 n.º 5 (vigor 1900-01-01). TRU level 97 (president) / 83 (vogal); n.º 7: a
member with a public employment relationship may opt for the origin pay. No representation allowance (n.º 6). -/
def boardPay (r : BoardRole) (publicEmployment optsForOrigin : Bool) : BoardPay :=
  if publicEmployment && optsForOrigin then .originPay
  else match r with
    | .presidente => .truLevel 97
    | .vogal => .truLevel 83

/-- Source: DL 19/2021 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Representation allowance for board functions. -/
def boardRepresentationAllowance : Cents := 0

/-- Source: DL 19/2021 [anexo] art. 10 n.º 3 (vigor 2021-05-19). Members of a) to e): 1 + 1 + 6 + 3 + 3. -/
def councilAppointedMembers : Nat := 1 + 1 + 6 + 3 + 3

/-- Source: DL 19/2021 [anexo] art. 10 n.º 3 f) (vigor 2021-05-19). Two coopted members. -/
def councilCooptedMembers : Nat := 2

/-- Source: DL 19/2021 [anexo] art. 10 n.º 3 f) (vigor 2021-05-19). Cooptation: reasoned proposal subscribed by at
least one third of the a)-e) members, elected by an absolute majority of them. -/
def cooptationValid (subscribers votesFor : Nat) : Bool :=
  decide (3 * subscribers ≥ councilAppointedMembers) && decide (2 * votesFor > councilAppointedMembers)

/-- Source: DL 19/2021 [anexo] art. 10 n.º 7 (vigor 2021-05-19). General rule: absolute majority of the votes of members present. -/
def councilDeliberates (present votesFor : Nat) : Bool := decide (votesFor ≤ present) && decide (2 * votesFor > present)

/-- Source: DL 19/2021 [anexo] art. 11 n.º 1 a) (vigor 1900-01-01). Electing the council's president and (b))
proposing board members require an absolute majority of all members. -/
def councilElects (members votesFor : Nat) : Bool := decide (2 * votesFor > members)

theorem cooptation_thresholds :
    cooptationValid 5 8 = true ∧ cooptationValid 4 14 = false ∧ cooptationValid 14 7 = false := by decide

theorem council_size : councilAppointedMembers + councilCooptedMembers = 16 := rfl

/-- An election under art. 11 always also meets the art. 10 n.º 7 rule; the converse fails with absences. -/
theorem elects_implies_deliberates (members present v : Nat) (hp : present ≤ members) (hv : v ≤ present)
    (h : councilElects members v = true) : councilDeliberates present v = true := by
  simp [councilElects, councilDeliberates] at *; omega

theorem deliberates_not_elects : councilDeliberates 9 5 = true ∧ councilElects 16 5 = false := by decide

/-! ## DL 34-B/2021 -/

inductive SiresTask | gestao | operacao | manutencao | contratacaoOperacional | modernizacao | ampliacao
  | contratacaoModernizacao
  deriving DecidableEq, Repr

inductive SiresEntity | siresp | sgmai
  deriving DecidableEq, Repr

/-- Source: DL 34-B/2021 [corpo] art. 3 n.º 1 (vigor 2022-01-11). Transitional period: after 2021-06-30 and before the entry into force of the act creating the new entity. -/
def transitional (newActInForce : Option Date) (d : Date) : Bool :=
  decide (Date.mk 2021 6 30 < d) && match newActInForce with
    | some n => decide (d < n)
    | none => true

/-- Source: DL 34-B/2021 [corpo] art. 3 n.º 1 a) (vigor 2022-01-11). Competent entity in the transitional period:
SIRESP, S. A. for management, operation, maintenance and their contracting (a, b); SGMAI for modernisation,
expansion and their contracting (c). -/
def competentEntity : SiresTask → SiresEntity
  | .gestao | .operacao | .manutencao | .contratacaoOperacional => .siresp
  | .modernizacao | .ampliacao | .contratacaoModernizacao => .sgmai

/-- Source: DL 34-B/2021 [corpo] art. 3 n.º 2 (vigor 2022-01-11). End of the 18-month window counted from 2021-06-30. -/
def procurementWindowEnd : Date := addMonths ⟨2021, 6, 30⟩ 18

/-- Source: DL 34-B/2021 [corpo] art. 3 n.º 2 (vigor 2022-01-11). Contracts in the window fall under CCP art. 5 n.º 4 i). -/
def underCcpExclusion (contractDate : Date) : Bool :=
  decide (Date.mk 2021 6 30 < contractDate) && decide (contractDate ≤ procurementWindowEnd)

theorem procurement_window_end : procurementWindowEnd = ⟨2022, 12, 30⟩ := by decide

/-! ## DL 114-E/2023 -/

/-- Source: DL 114-E/2023 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Entry into force: day after publication (2023-12-07). -/
def dl114eInForce : Date := (Date.mk 2023 12 7).addDays 1

/-- Source: DL 114-E/2023 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Request for revision within 180 days after entry
into force; n.º 2: the recomposition never gives retroactive payment. -/
def revisionRequestInTime (request : Date) : Bool :=
  decide (dl114eInForce ≤ request) && decide (request ≤ dl114eInForce.addDays 180)

/-- Source: DL 114-E/2023 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Retroactive amount due on recomposition. -/
def recompositionRetroactive (_monthsBack : Nat) : Cents := 0

theorem dl114e_revision_last_day : dl114eInForce.addDays 180 = ⟨2024, 6, 5⟩ := by decide +kernel

/-! ## DL 119/2023 -/

/-- Source: DL 119/2023 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The strategic plan for SOFID is due 90 days after receipt of the audit results. -/
def strategicPlanDeadline (auditsReceived : Date) : Date := auditsReceived.addDays 90

/-- Source: DL 119/2023 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The State may transfer its SOFID stake to BPF
(capital increase in kind) only after: audits before the CSC art. 28 report (n.º 1), strategic plan approved
(n.º 2), activity plan and budget prepared (n.º 3), and the other legal formalities. -/
def transferAllowed (auditsDone auditsBeforeReport planApproved activityPlanDone otherFormalities : Bool) : Bool :=
  auditsDone && auditsBeforeReport && planApproved && activityPlanDone && otherFormalities

/-- Source: DL 119/2023 [corpo] art. 4 (vigor 1900-01-01). Art. 2 (executive BPF board members may hold unpaid
executive functions at SOFID) applies only until 2026-12-31. -/
def accumulationAllowed (bpfExecutive sofidExecutive sofidUnpaid : Bool) (d : Date) : Bool :=
  bpfExecutive && sofidExecutive && sofidUnpaid && decide (d ≤ Date.mk 2026 12 31)

/-! ## DL 70/2023 -/

/-- Source: DL 70/2023 [corpo] art. 2 n.º 1 (vigor 2025-08-22). Concession extended, with effect from 2024-01-01, until 2026-12-31. -/
def concessionEnd : Date := ⟨2026, 12, 31⟩

/-- Source: DL 70/2023 [corpo] art. 2 n.º 2 (vigor 2025-08-22). The Baixo Cávado system rules remain in force on `d`. -/
def systemRulesInForce (d : Date) : Bool := within ⟨2024, 1, 1⟩ d concessionEnd

/-- Source: DL 70/2023 [corpo] art. 3 n.º 1 (vigor 2025-08-22). Extinction of the multimunicipal system. -/
def extinctionDate : Date := ⟨2027, 1, 1⟩

theorem extinction_follows_concession : concessionEnd.addDays 1 = extinctionDate := by decide +kernel

/-- Source: DL 70/2023 [corpo] art. 3 n.º 4 (vigor 2025-08-22). Indication made in the 30 days before 2027-01-01. -/
def indicationInWindow (d : Date) : Bool := decide (d < extinctionDate) && decide (Date.mk 2026 12 2 ≤ d)

inductive AssetDestination | keptByConcessionaire | intermunicipalEntity | municipalitiesJointly
  deriving DecidableEq, Repr

/-- Source: DL 70/2023 [corpo] art. 3 n.º 3 (vigor 2025-08-22). Destination of the concession assets: kept if the
concessionaire is the delegatária and its shareholding meets RJSEL art. 68 n.º 3; otherwise to the entity indicated
in the n.º 4 window (n.º 2), or to the municipalities jointly if none was indicated in time. -/
def assetDestination (designatedDelegataria shareholdingCompliant : Bool) (indication : Option Date) :
    AssetDestination :=
  if designatedDelegataria && shareholdingCompliant then .keptByConcessionaire
  else match indication with
    | some d => if indicationInWindow d then .intermunicipalEntity else .municipalitiesJointly
    | none => .municipalitiesJointly

structure ConcessionAsset where
  correctedNetValue : Cents
  newInvestment : Bool        -- expansion or modernisation
  inContract : Bool           -- foreseen in the concession contract
  atOwnCost : Bool
  approvedOrImposed : Bool    -- by the grantor

/-- Source: DL 70/2023 [corpo] art. 3 n.º 7 (vigor 2025-08-22). Compensation when no delegatária is designated:
corrected net book value of new expansion/modernisation investments not in the contract, at the concessionaire's
cost, approved or imposed by the grantor. `designated` is the "designated under n.º 3" condition. -/
def compensation (designated : Bool) (assets : List ConcessionAsset) : Cents :=
  if designated then 0
  else (assets.filter (fun a => a.newInvestment && !a.inContract && a.atOwnCost && a.approvedOrImposed)).foldr
    (fun a s => a.correctedNetValue + s) 0

/-- Designated but non-compliant shareholding: assets transfer, and compensation depends on reading n.º 7. -/
theorem compensation_readings_differ :
    assetDestination true false none = .municipalitiesJointly ∧
    compensation true [⟨1000, true, false, true, true⟩] = 0 ∧
    compensation (true && false) [⟨1000, true, false, true, true⟩] = 1000 := by decide

theorem indication_window :
    indicationInWindow ⟨2026, 12, 2⟩ = true ∧ indicationInWindow ⟨2026, 12, 1⟩ = false ∧
    indicationInWindow ⟨2027, 1, 1⟩ = false := by decide

/-! ## DL 31/2023 -/

/-- Source: DL 31/2023 [decreto] art. 19 (vigor 1900-01-01). Entry into force: first day of the month after publication (2023-05-05). -/
def dl31InForce : Date := ⟨2023, 6, 1⟩

/-- Source: DL 31/2023 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Deadline to adapt the CSTAF support services: three years after entry into force. -/
def adaptationDeadline : Date := addMonths dl31InForce 36

structure Placement where
  career : Nat
  category : Nat
  position : Nat
  deriving DecidableEq, Repr

/-- Source: DL 31/2023 [decreto] art. 16 n.º 1 (vigor 1900-01-01). STA workers supporting the CSTAF at publication
move to the CSTAF staff map in the same career, category and position; others are not covered. -/
def transferredPlacement (supportingCstafAtPublication : Bool) (p : Placement) : Option Placement :=
  if supportingCstafAtPublication then some p else none

theorem adaptation_deadline : adaptationDeadline = ⟨2026, 6, 1⟩ := by decide

/-! ## DR 8/1994 and DR 26/1995 -/

/-- Source: DR 8/1994 [decreto] art. 7 (vigor 1900-01-01). Entry into force: day after publication (1994-03-11). -/
def dr8InForce : Date := (Date.mk 1994 3 11).addDays 1

/-- Source: DR 8/1994 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Last day for Sintra and Cascais to name their vogal. -/
def dr8VogalDeadline : Date := dr8InForce.addDays 60

/-- Source: DR 26/1995 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Last day for Sines, Odemira, Aljezur and Vila do Bispo to designate their vogal: 60 days after entry into force. -/
def dr26VogalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Source: DR 8/1994 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Three-year mandate: last day in office. -/
def dr8MandateEnd (start : Date) : Date := addMonths start 36

/-- Source: DR 26/1995 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Three-year mandate: last day in office. -/
def dr26MandateEnd (start : Date) : Date := addMonths start 36

/-- Votes of the three-member comissão directiva: `none` = abstention/absence. -/
structure Votes where
  presidente : Option Bool
  vogal1 : Option Bool
  vogal2 : Option Bool

def Votes.count (v : Votes) (b : Bool) : Nat :=
  [v.presidente, v.vogal1, v.vogal2].countP (· == some b)

/-- Source: DR 8/1994 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Decision with the president's casting vote (also
DR 26/1995 art. 5 n.º 6): majority wins; on a tie the president's vote decides; no decision otherwise. -/
def decision (v : Votes) : Option Bool :=
  if v.count true > v.count false then some true
  else if v.count false > v.count true then some false
  else v.presidente.bind (fun p => if v.count true = 0 then none else some p)

/-- Source: DR 26/1995 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Same casting-vote rule as DR 8/1994. -/
def decision26 (v : Votes) : Option Bool := decision v

/-- Source: DR 8/1994 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Ordinary meeting at least once a month (also DR 26/1995 art. 5 n.º 5). -/
def ordinaryMeetingDue (monthsSinceLastOrdinary : Nat) : Bool := decide (monthsSinceLastOrdinary ≥ 1)

/-- With all three members voting, there is never a tie, so the casting vote is never needed. -/
theorem casting_vote_needs_abstention (p a b : Bool) :
    let v : Votes := ⟨some p, some a, some b⟩
    v.count true ≠ v.count false := by
  cases p <;> cases a <;> cases b <;> decide

theorem casting_vote_decides :
    decision ⟨some true, some false, none⟩ = some true ∧ decision ⟨some false, none, some true⟩ = some false := by
  decide

end Law.Acts.Varios.P2038
