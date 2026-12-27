import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 76/2019 — electricity production licensing, registo prévio, security of supply, RNT/RND (batch 026)

All articles are in [anexo3] (the republished DL 172/2006 regime), all `vigor 1900-01-01` in the DB.

## Articles formalized
* art. 20 — producer's duties with a decidable content: 30-day caução (n.º 1 a)), monthly / annual data
  deadlines (n.º 1 i)), active-power adjustment above 1 MW (n.º 1 o)); caução = 2 % of the planned investment,
  capped at 10 M€ (n.º 2); caução forfeited / released (n.º 3).
* art. 20-A — experimental operation: liminar rejection, 10-day vistoria notice, 20-day / report + 10-day
  decision deadline, tacit approval.
* art. 20-B — exploitation licence: liminar rejection (d) replaceable by the vistoria report), 10-day decision,
  exhaustive refusal grounds, release of the caução on issue (n.º 7).
* art. 21 — vistoria deadlines (30 days, 8 days' notice, copies within 5 days) and their halving (n.º 8).
* art. 22 — transfer of the licence: only after the exploitation licence, averbamento term ≥ 30 days, lapse.
* art. 24 — caducidade grounds, six-month renunciation notice, caução lost on b) and e).
* art. 25 — revocation grounds (discretionary), six-month interruption test.
* art. 27-A — n.º 6 five-day upload after the platform outage ends (rest of the article is organisational).
* art. 27-B — registo prévio scope (renewable, one technology, ≤ 1 MW, total sale), 30-day refusal, caducidade
  (fees, 2 years, renunciation), caução forfeiture, transfer only after the certificate.
* art. 27-C — certificate deemed issued 10 days after the inspection report; inspections every six years.
* art. 27-D — guaranteed tariff = reference − largest discount, bidding waiver, annual quota by precedence,
  fallback to general remuneration, portaria by 15 December.
* art. 29 — insurance: annual proof by 31 January, claims within 2 years, 30-day insurer notice, CPI indexation.
* art. 30 — accident notification within 3 days; technical report trigger; restricted disclosure.
* art. 32 — RMSA (even years) / simplified report (odd years) by 31 May, publication by 31 July.
* art. 33 — publicity at least six months before the candidature deadline; launch conditions.
* art. 33-D — separate metering, real-time metering above 1 MW, telemetering on shared injection points.
* art. 34 / art. 38 — RNT 50-year / RND 35-year concession, award procedure, cost pass-through conditions.
* art. 36 / art. 36-A — PDIRT in odd years (annually for an OTI), proposal by end of Q1, statutory timeline.

## Modelling choices and readings
* Day periods are on an abstract day line (`Nat`); calendar deadlines use `Law.Date`. "N meses / anos" after a
  date is the same calendar day N months later, clamped to the month's last day (`addMonths`).
* The dates named for a delivery, a proof, a report, a publication or a proposal (arts. 20 n.º 1 i),
  27-D n.º 2, 29 n.º 2, 32 and 36-A n.º 1) pass from a Sunday or holiday to the next working day
  (`passaFim`, Código Civil, arts. 279 e) and 296). In the other reading they stay where they fall.
  On the abstract day line no end passes.
* Money in cents. 2 % of the investment is rounded down to the cent. Capacities in kW (1 MW = 1 000 kW).
* Art. 20 n.º 1 i) i): "até ao final de cada mês, os dados mensais referentes ao penúltimo mês anterior" —
  data of month M are due by the last day of month M + 2.
* Art. 21 n.º 8 halves "todos os prazos": deadlines are kept in half-days so the halved 5-day copy period
  (2,5 days) is exact (`revistoria_copies_half_day`).
* Art. 25 n.º 1 e): the interrupted time in the year is given as whole months (caller's measure), consecutive or
  not. Revocation is discretionary ("pode"); "reiteradamente" and n.º 3 weighing are judgment inputs.
* Art. 27-D n.º 5 "em função da precedência dos pedidos" is read as a strict queue (the first request that does
  not fit closes the quota); a greedy reading that skips it gives a different allocation (`quota_readings_differ`).
* Judgment calls (best practice, "prejuízos materiais importantes", "fundamentadamente", "justificada e
  eficiente") are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* Withdrawn as a finding: art. 20 n.º 3 releases the caução when the exploration starts and forfeits
  it when it does not start in time, while art. 20-B n.º 7 releases it already «Com a emissão da
  licença de exploração», which comes before the start (20-B n.º 1). DL 15/2022 art. 305 d) repealed
  «O Decreto-Lei n.º 172/2006, de 23 de agosto, na sua redação atual», which this anexo republishes.
  The database still prints the republication as in force. `caucao_release_vs_forfeit` stays as a
  property of the old text.
* Art. 27-B n.º 4 says "Decorrido o prazo previsto no artigo anterior", but the 30-day refusal period is in
  n.º 3 of the same article (art. 27-A has no such period); read as n.º 3.
* Art. 27-B n.º 6 cites "alíneas b), c) e d) do número anterior", but n.º 5 has only a)–c); and art. 27-B
  itself requires no caução. Modelled for b) and c) with the caução amount as input.
* Art. 20-A n.º 8 conditions tacit approval on a favourable grid-operator opinion, which a complete request
  (n.º 2 b)) already carries; harmless redundancy (`exp_tacit_needs_complete`).
* Art. 36-A n.º 11 joins the two refusal grounds with "e"; modelled literally (both needed) as written.
* Art. 34 n.º 1 allows another award procedure for the RNT; art. 38 n.º 1 requires a public tender for the RND.

## Findings
None.

## Left out
Pure duties without a decidable test (art. 20 n.º 1 b), c), f)–h), k)–n), p)), art. 27-A n.os 1–5 and 7
(platform, by portaria), art. 32-A (triaged), art. 33 n.os 2, 3 and 5, art. 36 n.os 1, 2, 5–7 (plan contents),
art. 36-A n.os 4–6 and 12 (scope of the opinions).
-/

namespace Law.Acts.DL_76_2019.P026

open Law
open Law.Prazos (addMonths mesesAntes passaFim)

/-! ## Calendar helpers -/

/-- Last day of month `m` of year `y`. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## Art. 20 — duties of the production licence holder; caução -/

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 1 a) (vigor 1900-01-01). Caução lodged within 30 days of the licence grant. -/
def caucaoTimely (grantDay lodgeDay : Nat) : Bool := lodgeDay ≤ grantDay + 30

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 1 i) (vigor 1900-01-01). Monthly data of month `m` of year `y` are due by the end of the second following month. -/
def monthlyDataDue (y m : Nat) : Date :=
  let n := y * 12 + (m - 1) + 2
  passaFim (endOfMonth (n / 12) (n % 12 + 1))

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 1 i) ii) (vigor 1900-01-01). Annual data of year `y` are due by 31 March of `y + 1`. -/
def annualDataDue (y : Nat) : Date := passaFim ⟨y + 1, 3, 31⟩

example : monthlyDataDue 2024 11 = ⟨2025, 1, 31⟩ := by decide +kernel
example : monthlyDataDue 2024 12 = ⟨2025, 2, 28⟩ := by decide +kernel

/-- 31 May 2026 is a Sunday, and 31 March 2024 was Easter Sunday. -/
example : monthlyDataDue 2026 3 = ⟨2026, 6, 1⟩ ∧ annualDataDue 2023 = ⟨2024, 4, 1⟩ := by
  decide +kernel

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 1 o) (vigor 1900-01-01). Active-power adjustment equipment only for plants above 1 MW (capacity in kW). -/
def needsActivePowerAdjust (capacityKW : Nat) : Bool := capacityKW > 1000

/-- 10 million euros, in cents. -/
def caucaoCap : Cents := 1000000000

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 2 (vigor 1900-01-01). Caução = 2 % of the planned investment (rounded down to the cent), never above 10 M€; `special` is the amount set under art. 5.º-B n.º 3 when that applies. -/
def caucaoAmount (investment : Cents) (special : Option Cents) : Cents :=
  match special with
  | some v => v
  | none => min (investment * 2 / 100) caucaoCap

/-- The 10 M€ cap binds exactly from a planned investment of 500 M€. -/
theorem caucao_cap_binds (inv : Cents) :
    caucaoAmount inv none = caucaoCap ↔ inv ≥ 50000000000 := by
  simp only [caucaoAmount, caucaoCap]
  unfold Cents at *
  omega

/-- History of a production licence relevant to its caução (days on an abstract line). -/
structure LicenceHistory where
  /-- day by which exploration must start (licence term plus extensions) -/
  startDeadline : Nat
  /-- day the exploitation licence (art. 20-B) was issued, if any -/
  explLicenceDay : Option Nat
  /-- day industrial exploration actually started, if any -/
  explStartDay : Option Nat
  deriving Repr

/-- Exploration started within the term (or its extensions). -/
def startedInTime (h : LicenceHistory) : Bool :=
  match h.explStartDay with
  | some s => s ≤ h.startDeadline
  | none => false

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 3 (vigor 1900-01-01). On day `t` the caução must be called and forfeited: exploration did not start in time. -/
def forfeitArt20 (h : LicenceHistory) (t : Nat) : Bool :=
  t > h.startDeadline && !startedInTime h

/-- Source: DL 76/2019 [anexo3] art. 20 n.º 3 (vigor 1900-01-01). On day `t` the caução is released under art. 20: exploration started in time, on or before `t`. -/
def releasedArt20 (h : LicenceHistory) (t : Nat) : Bool :=
  match h.explStartDay with
  | some s => s ≤ h.startDeadline && s ≤ t
  | none => false

/-- Source: DL 76/2019 [anexo3] art. 20-B n.º 7 (vigor 1900-01-01). The caução is released when the exploitation licence is issued. -/
def releasedArt20B (h : LicenceHistory) (t : Nat) : Bool :=
  match h.explLicenceDay with
  | some l => l ≤ t
  | none => false

/-- Under art. 20 alone, release and forfeiture never coincide. -/
theorem art20_release_forfeit_exclusive (h : LicenceHistory) (t : Nat) :
    ¬ (releasedArt20 h t = true ∧ forfeitArt20 h t = true) := by
  cases hs : h.explStartDay <;> simp_all [releasedArt20, forfeitArt20, startedInTime]

/-- Not a finding, because DL 15/2022 art. 305 d) repealed the republished DL 172/2006. In the old
text, an exploitation licence issued before the start deadline, with no start of exploration, leaves
the caução released under art. 20-B n.º 7 while art. 20 n.º 3 orders its forfeiture after the
deadline. -/
theorem caucao_release_vs_forfeit (h : LicenceHistory) (l t : Nat)
    (hl : h.explLicenceDay = some l) (hle : l ≤ h.startDeadline)
    (hns : h.explStartDay = none) (ht : t > h.startDeadline) :
    releasedArt20B h t = true ∧ forfeitArt20 h t = true := by
  simp [releasedArt20B, forfeitArt20, startedInTime, hl, hns]
  omega

/-! ## Art. 20-A — experimental operation -/

/-- A request for experimental operation (days on an abstract line). -/
structure ExpRequest where
  /-- instructed with all elements of n.º 2 a)–d) -/
  complete : Bool
  receipt : Nat
  /-- day of the written vistoria notice, if DGEG ordered one -/
  vistoriaNotice : Option Nat
  /-- day of the vistoria report, if already produced -/
  vistoriaReport : Option Nat
  /-- day of the express decision, if any -/
  decision : Option Nat
  gridOperatorFavourable : Bool
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 20-A n.º 3 (vigor 1900-01-01). Liminar rejection of an incomplete request. -/
def expLiminarReject (r : ExpRequest) : Bool := !r.complete

/-- Source: DL 76/2019 [anexo3] art. 20-A n.º 4 (vigor 1900-01-01). A vistoria counts only if notified within 10 days of the request. -/
def expVistoriaOrdered (r : ExpRequest) : Bool :=
  match r.vistoriaNotice with
  | some n => n ≤ r.receipt + 10
  | none => false

/-- Source: DL 76/2019 [anexo3] art. 20-A n.º 6 (vigor 1900-01-01). Decision deadline: 20 days from receipt, or 10 days after the vistoria report (unknown until the report exists). -/
def expDecisionDeadline (r : ExpRequest) : Option Nat :=
  if expVistoriaOrdered r then r.vistoriaReport.map (· + 10) else some (r.receipt + 20)

/-- Source: DL 76/2019 [anexo3] art. 20-A n.º 8 (vigor 1900-01-01). Tacit approval on day `t`: no express decision by the n.º 6 deadline and a favourable grid-operator opinion. -/
def expTacitApproval (r : ExpRequest) (t : Nat) : Bool :=
  r.complete && r.gridOperatorFavourable &&
  match expDecisionDeadline r with
  | some d => t > d && (match r.decision with | some x => x > d | none => true)
  | none => false

/-- Tacit approval never reaches a request that must be rejected liminarly. -/
theorem exp_tacit_needs_complete (r : ExpRequest) (t : Nat) :
    expTacitApproval r t = true → expLiminarReject r = false := by
  simp [expTacitApproval, expLiminarReject]
  intro h _ _; exact h

/-! ## Art. 20-B — exploitation licence -/

/-- The elements of art. 20-B n.º 2. -/
structure ExplElements where
  techDeclaration : Bool    -- a)
  insuranceProof : Bool     -- b)
  safetyAndWaste : Bool     -- c) (true when not required)
  gridOpinion : Bool        -- d)
  ghgTitle : Bool           -- e) (true when not required)
  sysManagerFavourable : Bool -- f)
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 20-B n.º 3 (vigor 1900-01-01). Liminar rejection unless all elements are present; d) may be replaced by the vistoria report. -/
def explLiminarReject (e : ExplElements) (vistoriaReport : Bool) : Bool :=
  !(e.techDeclaration && e.insuranceProof && e.safetyAndWaste &&
    (e.gridOpinion || vistoriaReport) && e.ghgTitle && e.sysManagerFavourable)

/-- Source: DL 76/2019 [anexo3] art. 20-B n.º 4 (vigor 1900-01-01). Decision within 10 days of receiving the vistoria report. -/
def explDecisionDeadline (reportDay : Nat) : Nat := reportDay + 10

/-- Source: DL 76/2019 [anexo3] art. 20-B n.º 5 (vigor 1900-01-01). Refusal only after prior hearing and only on the three listed grounds. -/
def explMayRefuse (heard nonconformity envLicenceRefused noGhgTitle : Bool) : Bool :=
  heard && (nonconformity || envLicenceRefused || noGhgTitle)

/-- Source: DL 76/2019 [anexo3] art. 20-B n.º 1 (vigor 1900-01-01). Industrial exploration of a generating group only with its exploitation licence. -/
def mayStartIndustrialExploration (hasExplLicence : Bool) : Bool := hasExplLicence

/-- With the vistoria on time (art. 21 n.º 1) and its report on that day, the decision is due within 40 days. -/
theorem expl_decision_bound (receipt vistoria : Nat) (hv : vistoria ≤ receipt + 30) :
    explDecisionDeadline vistoria ≤ receipt + 40 := by
  simp [explDecisionDeadline]; omega

/-! ## Art. 21 — vistorias -/

/-- Art. 21 deadlines in half-days: vistoria after the request, notice before the vistoria, delivery of copies. -/
structure VistoriaTerms where
  vistoria : Nat
  notice : Nat
  copies : Nat
  deriving Repr, DecidableEq

/-- Source: DL 76/2019 [anexo3] art. 21 n.os 1, 3, 7 e 8 (vigor 1900-01-01). 30 days, 8 days' notice, copies within 5 days; all halved for the new and last vistoria. Units: half-days. -/
def vistoriaTerms (repeatVistoria : Bool) : VistoriaTerms :=
  let base : VistoriaTerms := ⟨2 * 30, 2 * 8, 2 * 5⟩
  if repeatVistoria then ⟨base.vistoria / 2, base.notice / 2, base.copies / 2⟩ else base

/-- Halving the 5-day copy period gives 2,5 days: not a whole number of days. -/
theorem revistoria_copies_half_day : (vistoriaTerms true).copies % 2 = 1 := by decide

/-! ## Art. 22 — transfer of the production licence -/

/-- Source: DL 76/2019 [anexo3] art. 22 n.os 1 e 6 (vigor 1900-01-01). Transfer authorisable only if the award requirements are met and the exploitation licence was issued. -/
def transferAuthorisable (requirementsMet explLicenceIssued : Bool) : Bool :=
  requirementsMet && explLicenceIssued

/-- Source: DL 76/2019 [anexo3] art. 22 n.º 3 (vigor 1900-01-01). The term fixed for the averbamento may not be under 30 days. -/
def averbamentoTermValid (fixedDays : Nat) : Bool := 30 ≤ fixedDays

/-- Source: DL 76/2019 [anexo3] art. 22 n.º 5 (vigor 1900-01-01). The authorisation lapses on day `t` if the transfer contract was not concluded within the fixed term. -/
def transferAuthLapsed (authDay fixedDays : Nat) (contractDay : Option Nat) (t : Nat) : Bool :=
  t > authDay + fixedDays &&
  match contractDay with
  | some c => c > authDay + fixedDays
  | none => true

/-! ## Art. 24 — caducidade -/

/-- The caducity grounds of art. 24 n.º 1 (c) revoked). -/
structure CaducityFacts where
  noCaucao : Bool           -- a)
  noTimelyStart : Bool      -- b)
  newLicence : Bool         -- d)
  renounced : Bool          -- e) (valid renunciation)
  dissolution : Bool        -- f)
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 24 n.º 1 e) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Renunciation needs at least six months' written notice unless
the licensing entity accepts less. -/
def renunciationValid (declaration effect : Date) (shorterConsented : Bool) : Bool :=
  shorterConsented || decide (declaration ≤ mesesAntes effect 6)

/-- Source: DL 76/2019 [anexo3] art. 24 n.º 1 (vigor 1900-01-01). The licence lapses on any listed ground. -/
def licenceLapses (f : CaducityFacts) : Bool :=
  f.noCaucao || f.noTimelyStart || f.newLicence || f.renounced || f.dissolution

/-- Source: DL 76/2019 [anexo3] art. 24 n.º 2 (vigor 1900-01-01). Lapse on b) or e) implies loss of the art. 20 caução, reverting to the CIEG. -/
def caducityForfeitsCaucao (f : CaducityFacts) : Bool := f.noTimelyStart || f.renounced

/-- For an effect on 28 February the last day is 28 August. -/
example : renunciationValid ⟨2025, 8, 28⟩ ⟨2026, 2, 28⟩ false = true := by decide
example : renunciationValid ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ false = false := by decide

/-! ## Art. 25 — revocation -/

/-- Facts relevant to revocation under art. 25 n.º 1. -/
structure RevocationFacts where
  dutyBreach : Bool            -- a)
  inspectionOrdersIgnored : Bool -- b)
  noInsurance : Bool           -- c)
  reportsRepeatedlyMissing : Bool -- d) (judgment: "reiteradamente")
  abandoned : Bool             -- e)
  interruptedMonthsInYear : Nat -- e) consecutive or interpolated
  technicalReasons : Bool      -- e)
  unlicensedSubstantialChange : Bool -- f)
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 25 n.os 1 e 2 (vigor 1900-01-01). The licensing entity may revoke, after prior hearing, on a listed ground; interruption counts from six months in a year not due to technical reasons. -/
def mayRevoke (f : RevocationFacts) (heard : Bool) : Bool :=
  heard &&
  (f.dutyBreach || f.inspectionOrdersIgnored || f.noInsurance || f.reportsRepeatedlyMissing ||
   ((f.abandoned || decide (f.interruptedMonthsInYear ≥ 6)) && !f.technicalReasons) ||
   f.unlicensedSubstantialChange)

/-! ## Art. 27-A — electronic platform -/

/-- Source: DL 76/2019 [anexo3] art. 27-A n.º 6 (vigor 1900-01-01). Elements sent by e-mail during an outage must be uploaded by DGEG within 5 days of the outage ending. -/
def uploadTimely (outageEnd uploadDay : Nat) : Bool := uploadDay ≤ outageEnd + 5

/-! ## Art. 27-B — registo prévio -/

/-- A small production unit. -/
structure SmallUnit where
  renewable : Bool
  singleTechnology : Bool
  capacityKW : Nat
  totalSaleToGrid : Bool
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 1 (vigor 1900-01-01). Subject to registo prévio and exploitation certificate: renewable, one technology, up to 1 MW, total sale to the grid. -/
def registoScope (u : SmallUnit) : Bool :=
  u.renewable && u.singleTechnology && u.capacityKW ≤ 1000 && u.totalSaleToGrid

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 3 (vigor 1900-01-01). DGEG may refuse the registo only within 30 days. -/
def registoRefusalTimely (receipt refusalDay : Nat) : Bool := refusalDay ≤ receipt + 30

/-- Status of a registo prévio. -/
structure Registo where
  /-- day the registo was accepted (express acceptance, or end of the 30-day period) -/
  accepted : Date
  feesPaidInTime : Bool
  certificateRequest : Option Date
  renounced : Bool
  deriving Repr

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 5 (vigor 1900-01-01). On `today` the registo has lapsed: fees unpaid, no certificate request within two years of acceptance, or renunciation. -/
def registoLapsed (r : Registo) (today : Date) : Bool :=
  let limit := addMonths r.accepted 24
  !r.feesPaidInTime ||
  (match r.certificateRequest with
   | some d => decide (limit < d)
   | none => decide (limit < today)) ||
  r.renounced

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 6 (vigor 1900-01-01). Lapse under n.º 5 b) (2 years) or c) (renunciation) forfeits the caução lodged; "d)" does not exist. -/
def registoForfeitsCaucao (r : Registo) (today : Date) : Bool :=
  (match r.certificateRequest with
   | some d => decide (addMonths r.accepted 24 < d)
   | none => decide (addMonths r.accepted 24 < today)) || r.renounced

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 7 (vigor 1900-01-01). Change of holder by mere averbamento, only after the exploitation certificate. -/
def registoTransferAllowed (certificateIssued : Bool) : Bool := certificateIssued

/-- Source: DL 76/2019 [anexo3] art. 27-B n.º 8 (vigor 1900-01-01). Revocation after hearing when the activity is non-compliant and DGEG's recommendations were not met in the fixed term. -/
def registoRevoked (heard nonCompliant recommendationsUnmet : Bool) : Bool :=
  heard && nonCompliant && recommendationsUnmet

/-- Source: DL 76/2019 [anexo3] art. 33-D n.º 4 (vigor 1900-01-01). Real-time metering of injected energy for plants above 1 MW (kW). -/
def needsRealTimeMetering (capacityKW : Nat) : Bool := capacityKW > 1000

/-- No unit under registo prévio needs real-time metering or active-power adjustment equipment. -/
theorem registo_units_exempt_realtime (u : SmallUnit) (h : registoScope u = true) :
    needsRealTimeMetering u.capacityKW = false ∧ needsActivePowerAdjust u.capacityKW = false := by
  simp [registoScope] at h
  simp [needsRealTimeMetering, needsActivePowerAdjust]
  omega

/-! ## Art. 27-C — exploitation certificate -/

/-- Source: DL 76/2019 [anexo3] art. 27-C n.os 3 e 4 (vigor 1900-01-01). The certificate (and grid connection) is deemed issued 10 days after the conforming inspection report is submitted. -/
def certificateDeemedIssued (reportDay t : Nat) (expressIssued : Bool) : Bool :=
  expressIssued || t ≥ reportDay + 10

/-- Source: DL 76/2019 [anexo3] art. 27-C n.º 6 (vigor 1900-01-01). Periodic inspection due six years after the previous one. -/
def nextInspectionDue (previous : Date) : Date := addMonths previous 72

/-! ## Art. 27-D — remuneration -/

/-- Source: DL 76/2019 [anexo3] art. 27-D n.º 1 (vigor 1900-01-01). Guaranteed tariff: reference tariff less the largest discount offered. -/
def awardedTariff (reference : Cents) (discounts : List Cents) : Cents :=
  reference - discounts.foldl max 0

/-- Source: DL 76/2019 [anexo3] art. 27-D n.os 3 e 4 (vigor 1900-01-01). No bidding when the reference is the average of the last national procedure and the unit uses the same primary source. -/
def biddingWaived (referenceIsProcedureAverage samePrimarySource : Bool) : Bool :=
  referenceIsProcedureAverage && samePrimarySource

/-- Source: DL 76/2019 [anexo3] art. 27-D n.º 2 (vigor 1900-01-01). The reference-tariff portaria is due by 15 December of each year. -/
def portariaDue (y : Nat) : Date := passaFim ⟨y, 12, 15⟩

/-- Source: DL 76/2019 [anexo3] art. 27-D n.º 5 (vigor 1900-01-01). Annual quota by precedence, read as a strict queue: request `i` gets guaranteed remuneration iff the requests up to and including it fit the quota. -/
def quotaQueue (quota : Nat) (reqs : List Nat) : List Bool :=
  (reqs.foldl (fun (acc : Nat × List Bool) r =>
    (acc.1 + r, acc.2 ++ [decide (acc.1 + r ≤ quota)])) (0, [])).2

/-- Alternative greedy reading of art. 27-D n.º 5: a request that does not fit is skipped. -/
def quotaGreedy (quota : Nat) (reqs : List Nat) : List Bool :=
  (reqs.foldl (fun (acc : Nat × List Bool) r =>
    if acc.1 + r ≤ quota then (acc.1 + r, acc.2 ++ [true]) else (acc.1, acc.2 ++ [false])) (0, [])).2

/-- The two readings of "precedência dos pedidos" differ: a small late request fits only under the greedy one. -/
theorem quota_readings_differ :
    quotaQueue 800 [600, 500, 100] = [true, false, false] ∧
    quotaGreedy 800 [600, 500, 100] = [true, false, true] := by decide

/-- Source: DL 76/2019 [anexo3] art. 27-D n.os 1 e 6 (vigor 1900-01-01). Guaranteed remuneration while its term runs (if chosen); general remuneration otherwise and afterwards. -/
def guaranteedApplies (choseGuaranteed : Bool) (start durationDays t : Nat) : Bool :=
  choseGuaranteed && t < start + durationDays

/-- With non-negative discounts the awarded tariff never exceeds the reference. -/
theorem awardedTariff_le (reference : Cents) (ds : List Cents) :
    awardedTariff reference ds ≤ reference := by
  have key : ∀ (l : List Cents) (a : Cents), 0 ≤ a → 0 ≤ l.foldl max a := by
    intro l; induction l with
    | nil => intro a h; simpa using h
    | cons x xs ih => intro a h; exact ih _ (Int.le_trans h (Int.le_max_left a x))
  have := key ds 0 (Int.le_refl 0)
  simp only [awardedTariff]; unfold Cents at *; omega

/-! ## Art. 29 — insurance -/

/-- Source: DL 76/2019 [anexo3] art. 29 n.º 2 (vigor 1900-01-01). Proof of the policy for year `y` by 31 January. -/
def insuranceProofDue (y : Nat) : Date := passaFim ⟨y, 1, 31⟩

/-- Source: DL 76/2019 [anexo3] art. 29 n.º 4 (vigor 1900-01-01). A claim is covered if the loss occurred during the policy and was claimed within two years. -/
def claimCovered (policyStart policyEnd occurrence claim : Date) : Bool :=
  decide (policyStart ≤ occurrence) && decide (occurrence ≤ policyEnd) &&
  decide (claim ≤ addMonths occurrence 24)

/-- Source: DL 76/2019 [anexo3] art. 29 n.º 6 (vigor 1900-01-01). The resolution binds third parties only if the insurer informed the licensing entity within 30 days of its effect. -/
def resolutionOpposable (effectDay noticeDay : Nat) : Bool := noticeDay ≤ effectDay + 30

/-- Source: DL 76/2019 [anexo3] art. 29 n.º 3 (vigor 1900-01-01). Minimum capital updated on 31 March by the CPI (Rate in milli-percent, 100 % = 100 000), rounded down to the cent. -/
def indexedCapital (capital : Cents) (cpi : Rate) : Cents := capital * (100000 + cpi) / 100000

/-! ## Art. 30 — accidents -/

/-- Source: DL 76/2019 [anexo3] art. 30 n.º 1 (vigor 1900-01-01). Accidents notified to the licensing entity and labour inspection within 3 days. -/
def accidentNoticeTimely (occurrence notice : Nat) : Bool := notice ≤ occurrence + 3

/-- Source: DL 76/2019 [anexo3] art. 30 n.os 2 e 4 (vigor 1900-01-01). Technical report required on deaths, serious injuries or important damage; disclosed only to inquiring / judicial authorities on request, or to the injured. -/
def technicalReportRequired (deaths seriousInjuries importantDamage : Bool) : Bool :=
  deaths || seriousInjuries || importantDamage

/-- Source: DL 76/2019 [anexo3] art. 30 n.º 4 (vigor 1900-01-01). Who may receive the technical report. -/
def reportDisclosable (authorityRequested injuredParty : Bool) : Bool := authorityRequested || injuredParty

/-! ## Art. 32 — security of supply reports -/

/-- Source: DL 76/2019 [anexo3] art. 32 n.os 1 e 4 (vigor 1900-01-01). Full RMSA in even years, simplified report in odd years; both due to the minister by 31 May. Returns (isFullRMSA, deadline). -/
def supplyReportDue (y : Nat) : Bool × Date := (y % 2 == 0, passaFim ⟨y, 5, 31⟩)

/-- Source: DL 76/2019 [anexo3] art. 32 n.º 5 (vigor 1900-01-01). The RMSA is published on DGEG's site by 31 July. -/
def rmsaPublicationDue (y : Nat) : Date := passaFim ⟨y, 7, 31⟩

/-- 31 May 2026 is a Sunday: the RMSA of that year is due on 1 June. -/
example : supplyReportDue 2026 = (true, ⟨2026, 6, 1⟩) := by decide +kernel

/-! ## Art. 33 — tenders in special situations -/

/-- Source: DL 76/2019 [anexo3] art. 33 n.º 1 (vigor 1900-01-01). The minister may launch a tender for needs identified in the RMSA not satisfiable under the general regime. -/
def mayLaunchTender (needInRMSA notSatisfiableGeneral : Bool) : Bool := needInRMSA && notSatisfiableGeneral

/-- Source: DL 76/2019 [anexo3] art. 33 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Published in DR and OJEU at least six months before the
candidature deadline. -/
def tenderPublicityTimely (publication candidatureDeadline : Date) : Bool :=
  decide (publication ≤ mesesAntes candidatureDeadline 6)

/-! ## Art. 33-D — metering -/

/-- Source: DL 76/2019 [anexo3] art. 33-D n.º 5 (vigor 1900-01-01). Telemetering per plant when an injection point is shared by plants with different primary sources or remuneration regimes. -/
def needsTelemetering (plants : List (Nat × Nat)) : Bool :=
  match plants with
  | [] => false
  | (s, r) :: rest => rest.any (fun p => p.1 != s || p.2 != r)

/-! ## Arts. 34 and 38 — RNT and RND concessions -/

/-- Source: DL 76/2019 [anexo3] art. 34 n.º 4 (vigor 1900-01-01). RNT concession end: 50 years after the contract. -/
def rntConcessionEnd (contract : Date) : Date := addMonths contract (50 * 12)

/-- Source: DL 76/2019 [anexo3] art. 38 n.º 4 (vigor 1900-01-01). RND concession end: 35 years after the contract. -/
def rndConcessionEnd (contract : Date) : Date := addMonths contract (35 * 12)

/-- Source: DL 76/2019 [anexo3] art. 34 n.º 1 (vigor 1900-01-01). RNT award by public tender unless public procurement rules allow another procedure. -/
def rntPublicTenderRequired (otherProcedureAllowed : Bool) : Bool := !otherProcedureAllowed

/-- Source: DL 76/2019 [anexo3] art. 34 n.º 8 (vigor 1900-01-01). Supervision-support costs pass into the global use-of-system tariff only with prior DGEG authorisation and if justified and efficient. Same rule: art. 38 n.º 7. -/
def costsPassThrough (priorAuthorisation justified efficient : Bool) : Bool :=
  priorAuthorisation && justified && efficient

/-- Source: DL 76/2019 [anexo3] art. 38 n.º 7 (vigor 1900-01-01). RND supervision-support costs: same conditions as for the RNT. -/
def rndCostsPassThrough (priorAuthorisation justified efficient : Bool) : Bool :=
  costsPassThrough priorAuthorisation justified efficient

/-! ## Arts. 36 and 36-A — PDIRT -/

/-- Source: DL 76/2019 [anexo3] art. 36 n.os 3 e 4 (vigor 1900-01-01). PDIRT drawn up in odd years, or every year if the concessionaire is an OTI. -/
def pdirtYear (isOTI : Bool) (y : Nat) : Bool := isOTI || y % 2 == 1

/-- Source: DL 76/2019 [anexo3] art. 36-A n.º 1 (vigor 1900-01-01). Proposal due to DGEG and ERSE by the end of the first quarter of a PDIRT year. -/
def pdirtProposalDue (isOTI : Bool) (y : Nat) : Option Date :=
  if pdirtYear isOTI y then some (passaFim ⟨y, 3, 31⟩) else none

/-- Source: DL 76/2019 [anexo3] art. 36-A n.os 2, 3 e 7 a 10 (vigor 1900-01-01). Latest approval day: 22 + 30 + 22 days (ERSE consultation), 30 (opinions), 60 (final proposal), 15 (DGEG), 15 (to Parliament), Parliament's time, 30 (decision). -/
def pdirtLatestApproval (receipt parliamentDays : Nat) : Nat :=
  receipt + 22 + 30 + 22 + 30 + 60 + 15 + 15 + parliamentDays + 30

/-- Source: DL 76/2019 [anexo3] art. 36-A n.º 11 (vigor 1900-01-01). The minister may refuse approval (reasoned) if the final proposal omits the ordered changes and lacks the needed investments (literal "e"). -/
def pdirtMayRefuse (reasoned omitsChanges lacksInvestments : Bool) : Bool :=
  reasoned && omitsChanges && lacksInvestments

/-- Outside Parliament's own time, the statutory PDIRT procedure takes at most 224 days. -/
theorem pdirt_statutory_span (receipt parliamentDays : Nat) :
    pdirtLatestApproval receipt parliamentDays = receipt + parliamentDays + 224 := by
  simp [pdirtLatestApproval]; omega

end Law.Acts.DL_76_2019.P026
