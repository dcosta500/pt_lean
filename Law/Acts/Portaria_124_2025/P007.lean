import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 124/2025 — afforestation of agricultural and non-agricultural land (PEPAC eixo C), batch 007

## Articles formalized
* art. 3 (definitions): a) "áreas contíguas" (gap ≤ 20 m, `contiguousGap`), i)/j) afforestation as
  first installation (`afforestationKind`), n) "povoamento florestal" (`isPovoamento`), p) "terras
  agrícolas" (`terrasAgricolas`), q) "terras não agrícolas" (`terrasNaoAgricolas`). The other
  definitions only name entities and are used as named inputs (`BenKind`).
* art. 8 (operation eligibility: contiguous area ≥ 0,50 ha net of infrastructure-only areas, total
  investment ≥ 5 000 €, RJAAR authorisation / PGF with the late-issue rule of n.ºs 4–6, double funding,
  State land).
* art. 9 (temporal eligibility of expenses, n.º 4; species mix above 50 ha, n.º 5; exclusions n.ºs 6–7;
  per-candidatura anexo I limits, n.º 3, as parameters).
* art. 11 (cumulative cap 3 M€ / 1,5 M€, n.ºs 5–6; single-beneficiary rule at 50 % of capital, n.º 7;
  progressive reduction of the anexo II level by 10 / 20 p.p. above 250 000 € / 500 000 €, n.ºs 9–10).
* art. 15 (45 / 60 / 5 dias úteis; hearing before decision), art. 16 (30 dias úteis, caducidade),
  art. 17 (retention, five-year locks, 90-day non-interruption, 3 dias úteis notice, revocation grounds,
  unit-cost proof), art. 18 (start 6 / conclusion 24 months from the termo de aceitação), art. 20
  (advance ≤ 50 % with 100 % guarantee, ≥ 10 % per request, 90-day intercalary and final requests,
  accepted payment means, closing-year rule), art. 21 (45 dias úteis), art. 24 (reduction when the
  declared amount exceeds the validated one by more than 10 %, cap at total support).

## Modelling choices
* Money in cents, percentages in milli-percent (`Rate`), areas in m² (0,50 ha = 5 000 m²,
  50 ha = 500 000 m²), lengths in cm (20 m = 2 000 cm, 5 m = 500 cm).
* "dias úteis" via `Law.Prazos.addC (Cal.biz C)` (day numbers as `Date.toDays`), "dias seguidos" via
  `Date.addDays`, months via `Law.Prazos.addMonths`; "seis meses antes" is its mirror (`sixMonthsBefore`).
* art. 3 q): "não tiveram atividade agrícola nos últimos cinco anos" is read as: whole years since the
  last agricultural activity ≥ 5; p) "com atividade agrícola" as current activity (0 years).
* art. 8 n.º 5 / n.º 6: the analysis period "nos termos do n.º 3 do artigo 15.º" is the 45 dias úteis
  counted from the application deadline (`opinionDeadline`).
* art. 9 n.º 4: "após a data de submissão" read strictly (expense date > submission date).
* art. 11 n.º 5–6: "redução proporcional" of the accumulated investment is encoded as cutting the
  current candidatura to what still fits under the cap (`cappedEligible`); the investment of the
  typologies C.3.2.4 / C.3.2.7 / C.3.2.8 is not counted.
* art. 11 n.ºs 9–10: the reduced levels apply bracket by bracket (n.º 10 "de forma progressiva aos
  valores correspondentes a cada escalão"); the anexo II level is a parameter; a level below the
  reduction is floored at 0. The weighted average level is `supportX / E`.
* art. 24 n.º 3: "diferença ... superior a 10 %" — main reading on the validated amount (`payable`),
  alternative on the declared amount (`payableDeclBase`).
* "fundamento suscetível de determinar a revogação" is a ground (Bool), not an automatic outcome.

## Findings
* art. 3 p) + q) (`recently_abandoned_land_gap`; depends on the reading): «Terras agrícolas» need
  «atividade agrícola, em conformidade com o estabelecido no artigo 4.º do Regulamento (UE)
  2021/2115»; «Terras não agrícolas» had none «nos últimos cinco anos».
  - If that activity is current cultivation, an agricultural SIP surface (not one of the listed
    permanent crops) that stopped being cultivated 1 to 4 years ago is neither, so its afforestation
    is neither of the two investment types of art. 6 a) (read from the DB: "Florestação de terras
    agrícolas e não agrícolas").
  - If, by the EU regulation, the activity includes keeping the surface fit for cultivation, land
    left fallow and kept in that state is still «terra agrícola» and the defect disappears for it.
    The regulation is not in the DB, and no definition encodes that reading.

## Notes (not findings)
* art. 9 n.º 5 says "áreas contínuas superiores a 50 hectares", while art. 3 a) defines only
  "áreas contíguas" (gaps ≤ 20 m allowed). If "contínuas" is read as uninterrupted, a 60 ha planting
  split by a 15 m road (two 30 ha blocks) escapes the species-mix rule; read as "contíguas" it does not
  (`continuous_vs_contiguous`). Possibly deliberate, so recorded as a reading.
* art. 11 n.º 9 alone (one reduced level for the whole investment) would create cliffs at 250 000 € and
  500 000 € (`flat_reading_cliff`); n.º 10 avoids them: the progressive support is monotone
  (`support_mono`) and the reduction is exactly 10 p.p. of the second bracket plus 20 p.p. of the third
  (`reduction_exact`).
* art. 11: an OPF or the manager of a single baldio gets the lower 1,5 M€ cap of n.º 5 b) but is exempt
  from the n.º 9 reductions; the two lists differ but do not conflict.
* art. 8 n.º 1 e) accepts "autorização ou comunicação prévia", but the late-issue rule of n.º 5 covers
  only the autorização; a pending comunicação prévia does not satisfy e) at submission.
* art. 20 n.º 6 (each request ≥ 10 % of the approved public expenditure) allows at most 10 requests
  (`at_most_ten_requests`); with the 90-day cadence of art. 17 n.º 2 f) the first and last of them can
  be at most 810 days apart (`cadence_span`). Longer operations (aviso or art. 18 n.º 2 extension) need
  the art. 17 n.º 4 extension of f) — a design tension with a discretionary valve, not a gap.
* art. 20 n.º 15 applies "No ano do encerramento": read by calendar year (`lastRequestTimely`).

## Left out
Anexos I–III (eligible expenses and limits, support levels, reduction grid) are parameters; obligations
without a decidable condition (art. 17 n.º 1 a)–c), e)–j), n.º 2 b)–d), n.º 3); art. 11 n.ºs 1–4
(form of the grant, fixed by the aviso); art. 21 n.ºs 3–5 and art. 24 n.º 1 (pointers to EU / national
rules).
-/

namespace Law.Acts.Portaria_124_2025.P007
open Law Law.Prazos

/-- `r` milli-percent of `x` cents, floored to a cent. -/
def rateOf (x : Cents) (r : Rate) : Cents := x * r / 100000

/-- The later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-- The same day six months earlier, clamped to the end of the month. -/
def sixMonthsBefore (t : Date) : Date :=
  let y := if t.m > 6 then t.y else t.y - 1
  let m := if t.m > 6 then t.m - 6 else t.m + 6
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## art. 3 — definitions -/

/-- Source: Portaria 124/2025 [decreto] art. 3 a) (vigor 2026-06-30). Two areas are contiguous when they
touch or are separated by elements (roads, paths, watercourses) at most 20 m (2 000 cm) wide. -/
def contiguousGap (gapCm : Nat) : Bool := decide (gapCm ≤ 2000)

/-- Source: Portaria 124/2025 [decreto] art. 3 n) (vigor 2026-06-30). "Povoamento florestal": cover
≥ 10 %, height at maturity > 5 m, area ≥ 0,50 ha, mean width ≥ 20 m. -/
def isPovoamento (cover : Rate) (heightCm areaM2 widthCm : Nat) : Bool :=
  decide (10000 ≤ cover) && decide (500 < heightCm) && decide (5000 ≤ areaM2) && decide (2000 ≤ widthCm)

/-- Land as recorded for art. 3 p)–q). -/
structure Land where
  /-- indicated in the SIP as agricultural surface -/
  sipAgricultural : Bool
  /-- permanent crop of alfarrobeira, castanheiro, medronheiro, nogueira, pinheiro-manso or sobreiro -/
  listedPermanentCrop : Bool
  /-- whole years since the last agricultural activity (0 = active now) -/
  yearsSinceActivity : Nat
  /-- unwooded forest surface -/
  unwoodedForest : Bool
  /-- whole years since it was last occupied by a povoamento florestal -/
  yearsSincePovoamento : Nat

/-- Source: Portaria 124/2025 [decreto] art. 3 p) (vigor 2026-06-30). "Terras agrícolas": SIP
agricultural surfaces, except the listed permanent crops, with (current) agricultural activity. -/
def terrasAgricolas (l : Land) : Bool :=
  l.sipAgricultural && !l.listedPermanentCrop && l.yearsSinceActivity == 0

/-- Source: Portaria 124/2025 [decreto] art. 3 q) (vigor 2026-06-30). "Terras não agrícolas": agricultural
surfaces without agricultural activity in the last five years, and unwooded forest surfaces not occupied
by povoamentos in the last ten years. -/
def terrasNaoAgricolas (l : Land) : Bool :=
  (l.sipAgricultural && decide (5 ≤ l.yearsSinceActivity)) ||
  (l.unwoodedForest && decide (10 ≤ l.yearsSincePovoamento))

inductive Afforestation | terrasAgricolas | terrasNaoAgricolas
  deriving DecidableEq, Repr

/-- Source: Portaria 124/2025 [decreto] art. 3 i)–j) (vigor 2026-06-30). Afforestation is the first
installation of forest species (sowing or planting); natural regeneration may be used only on
non-agricultural land. -/
def afforestationKind (l : Land) (firstInstallation naturalRegeneration : Bool) :
    Option Afforestation :=
  if !firstInstallation then none
  else if terrasAgricolas l && !naturalRegeneration then some .terrasAgricolas
  else if terrasNaoAgricolas l then some .terrasNaoAgricolas
  else none

/-! ## art. 8 — eligibility of operations -/

/-- A parcel of the area to intervene; `gapCm` is the width separating it from the previous one. -/
structure Parcel where
  areaM2 : Nat
  infraOnly : Bool
  gapCm : Nat

/-- Area counted for art. 8 n.º 1 a): parcels whose investment is exclusively infrastructure are not
counted (n.º 2). -/
def countedArea (ps : List Parcel) : Nat :=
  (ps.filter (fun p => !p.infraOnly)).foldl (fun s p => s + p.areaM2) 0

/-- Source: Portaria 124/2025 [decreto] art. 8 n.º 1 a), n.º 2 (vigor 2026-06-30). The area is one
contiguous area (art. 3 a)) of at least 0,50 ha, not counting infrastructure-only areas. -/
def areaOk (ps : List Parcel) : Bool :=
  (ps.drop 1).all (fun p => contiguousGap p.gapCm) && decide (5000 ≤ countedArea ps)

/-- State of a permit (RJAAR authorisation or PGF approval). -/
inductive Permit
  | valid
  /-- requested before submission; issued on that day (`Date.toDays`), if at all -/
  | requested (issuedOn : Option Nat)
  | missing

/-- Source: Portaria 124/2025 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Opinion on the candidaturas
within 45 dias úteis of the application deadline. -/
def opinionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 45

/-- Source: Portaria 124/2025 [decreto] art. 8 n.ºs 4–6 (vigor 2026-06-30). A permit condition (n.º 1 e)
or f)) holds if valid at submission, or if requested before submission and issued within the analysis
period of art. 15 n.º 3. -/
def permitOk (C : Cal) (appDeadline : Nat) : Permit → Bool
  | .valid => true
  | .requested (some d) => decide (d ≤ opinionDeadline C appDeadline)
  | .requested none => false
  | .missing => false

structure Operation where
  parcels : List Parcel
  totalInvestment : Cents
  /-- art. 6 type and art. 2 objectives -/
  typeAndObjectives : Bool
  technicallyCoherent : Bool
  /-- PROF species or species well adapted to the site -/
  speciesOk : Bool
  rjaar : Permit
  pgfRequired : Bool
  pgf : Permit
  /-- investments pending, approved or financed under FEADER / other EU funds -/
  otherFunding : Bool
  withdrawalFiled : Bool
  stateLand : Bool
  holderPrivateOrMunicipal : Bool

/-- Source: Portaria 124/2025 [decreto] art. 8 n.º 1 a)–g), n.ºs 2–6 (vigor 2026-06-30). Operation
eligibility. -/
def operationEligible (C : Cal) (appDeadline : Nat) (o : Operation) : Bool :=
  o.typeAndObjectives && areaOk o.parcels && decide (500000 ≤ o.totalInvestment) &&
  o.technicallyCoherent && o.speciesOk && permitOk C appDeadline o.rjaar &&
  (!o.pgfRequired || permitOk C appDeadline o.pgf) &&
  (!o.otherFunding || o.withdrawalFiled) &&
  (!o.stateLand || o.holderPrivateOrMunicipal)

/-! ## art. 9 — expenses -/

/-- Source: Portaria 124/2025 [decreto] art. 9 n.º 4 (vigor 2026-06-30). Expenses are eligible after
submission; those of anexo I points 8 and 9 from six months before submission. -/
def expenseDateOk (submission expense : Date) (annexPoint8or9 : Bool) : Bool :=
  if annexPoint8or9 then decide (sixMonthsBefore submission ≤ expense)
  else decide (submission < expense)

/-- Source: Portaria 124/2025 [decreto] art. 9 n.º 5 (vigor 2026-06-30). Afforestation of agricultural
land in a continuous area above 50 ha: PROF species to favour, and either broadleaves on ≥ 10 % of the
area or at least three species, the least abundant on ≥ 10 %. `shares` are the area shares per species. -/
def speciesMixOk (kind : Afforestation) (continuousAreaM2 : Nat) (prefSpecies : Bool)
    (broadleafShare : Rate) (shares : List Rate) : Bool :=
  if kind = .terrasAgricolas ∧ 500000 < continuousAreaM2 then
    prefSpecies && (decide (10000 ≤ broadleafShare) ||
      (decide (3 ≤ shares.length) && shares.all (fun s => decide (10000 ≤ s))))
  else true

/-- Source: Portaria 124/2025 [decreto] art. 9 n.ºs 6–7 (vigor 2026-06-30). Investments incompatible with
PEPAC commitments, or on an area with a similar approved operation or commitments in force under rural
development programmes, are not eligible. -/
def investmentNotExcluded (incompatiblePEPAC similarOrCommitments : Bool) : Bool :=
  !incompatiblePEPAC && !similarOrCommitments

/-- Source: Portaria 124/2025 [decreto] art. 9 n.º 3 (vigor 2026-06-30). Anexo I limits are checked per
candidatura and reduce the eligible investment proportionally (limit as parameter). -/
def withinAnnexLimit (eligible limit : Cents) : Cents := min eligible limit

/-! ## art. 11 — form, level and limits -/

inductive BenKind
  | zif | aigp | baldio | grupoBaldios | egf | ugf | opf | mataNacional
  | otherPrivate | otherPublic
  deriving DecidableEq, Repr

/-- Source: Portaria 124/2025 [decreto] art. 11 n.º 5 a)–b) (vigor 2026-06-30). Cumulative cap on eligible
investment: 3 M€ per ZIF, AIGP, group of baldios, EGF, UGF, Mata Nacional / Perímetro Florestal;
1,5 M€ for the other beneficiaries. -/
def cumulativeCap : BenKind → Cents
  | .zif | .aigp | .grupoBaldios | .egf | .ugf | .mataNacional => 300000000
  | _ => 150000000

/-- Source: Portaria 124/2025 [decreto] art. 11 n.ºs 5–6 (vigor 2026-06-30). The current candidatura is
cut to what still fits under the cumulative cap; investment of C.3.2.4 / .7 / .8 is not counted. -/
def cappedEligible (k : BenKind) (priorCounted current : Cents) (excludedTypology : Bool) : Cents :=
  if excludedTypology then current
  else min current (max 0 (cumulativeCap k - priorCounted))

/-- Source: Portaria 124/2025 [decreto] art. 11 n.º 7 (vigor 2026-06-30). Two candidates are one
beneficiary if one holds, directly or indirectly, ≥ 50 % of the other's capital, or both are ≥ 50 % held
by the same persons. -/
def sameBeneficiary (aInB bInA commonInA commonInB : Rate) : Bool :=
  decide (50000 ≤ aInB) || decide (50000 ≤ bInA) ||
  (decide (50000 ≤ commonInA) && decide (50000 ≤ commonInB))

/-- Source: Portaria 124/2025 [decreto] art. 11 n.º 9 (vigor 2026-06-30). The reductions apply to private
persons other than managers of ZIF, AIGP, baldio, groups of baldios, EGF, UGF and OPF. -/
def reductionApplies : BenKind → Bool
  | .otherPrivate => true
  | _ => false

/-- Width of the bracket `[lo, hi)` covered by `E`. -/
def seg (lo hi E : Int) : Int := max 0 (min E hi - lo)

/-- Source: Portaria 124/2025 [decreto] art. 11 n.ºs 8–10 (vigor 2026-06-30). Support in 10⁻⁵ cent:
anexo II level `L` up to 250 000 €, `L` − 10 p.p. on 250 000–500 000 €, `L` − 20 p.p. above, applied
bracket by bracket (the weighted average applies to the whole investment). -/
def supportX (L : Rate) (E : Cents) : Int :=
  L * seg 0 25000000 E + max 0 (L - 10000) * seg 25000000 50000000 E +
    max 0 (L - 20000) * max 0 (E - 50000000)

/-- Support for a beneficiary kind (no reduction when n.º 9 does not apply), in 10⁻⁵ cent. -/
def supportFor (k : BenKind) (L : Rate) (E : Cents) : Int :=
  if reductionApplies k then supportX L E else L * E

/-- art. 11 n.º 9 read alone: one reduced level for the whole investment (rejected by n.º 10). -/
def supportFlat (L : Rate) (E : Cents) : Int :=
  (if E > 50000000 then max 0 (L - 20000) else if E > 25000000 then max 0 (L - 10000) else L) * E

/-! ## art. 15–16 — analysis, decision, acceptance -/

/-- Source: Portaria 124/2025 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Decision within 60 dias úteis of
the application deadline. -/
def decisionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 60

/-- Source: Portaria 124/2025 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Communication within 5 dias úteis
of the decision. -/
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 124/2025 [decreto] art. 15 n.ºs 2, 5 (vigor 1900-01-01). A candidatura can be
approved only if requested documents were delivered, and a final decision needs the prior hearing. -/
def decisionAdmissible (documentsRequested documentsDelivered heard : Bool) : Bool :=
  (!documentsRequested || documentsDelivered) && heard

/-- Source: Portaria 124/2025 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The approval lapses if the termo
de aceitação is not submitted within 30 dias úteis of notification, unless a justified reason not
attributable to the beneficiary is accepted. -/
def approvalLapses (C : Cal) (notification submission : Nat) (justified : Bool) : Bool :=
  decide (addC C.biz notification 30 < submission) && !justified

/-! ## art. 17–18 — obligations and execution -/

/-- Source: Portaria 124/2025 [decreto] art. 17 n.º 1 d) (vigor 2026-06-30). Documents are kept three
years from the closure reference date, or longer if national or State-aid law sets a longer period. -/
def retentionEnd (closureRef : Date) (otherLegalYears : Nat) : Date :=
  addMonths closureRef (12 * max 3 otherLegalYears)

/-- Source: Portaria 124/2025 [decreto] art. 17 n.º 2 e), g) (vigor 2026-06-30). Leasing or selling
co-financed equipment, povoamentos or installations, or losing the holding of the areas, within five years
of the liquidation of the last payment without prior authorisation is a breach. -/
def fiveYearLockBreach (lastLiquidation event : Date) (authorised : Bool) : Bool :=
  decide (event < addMonths lastLiquidation 60) && !authorised

/-- Source: Portaria 124/2025 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Start and conclusion deadlines:
6 and 24 months from the authenticated termo de aceitação, unless the aviso provides otherwise, extendable
by the president (n.º 2). -/
def startDeadline (termo : Date) (avisoMonths : Option Nat) (ext : Option Date) : Date :=
  let d := addMonths termo (avisoMonths.getD 6)
  later d (ext.getD d)

/-- Conclusion deadline (art. 18 n.º 1, 24 months). -/
def conclusionDeadline (termo : Date) (avisoMonths : Option Nat) (ext : Option Date) : Date :=
  let d := addMonths termo (avisoMonths.getD 24)
  later d (ext.getD d)

/-- Source: Portaria 124/2025 [decreto] art. 17 n.º 2 a), n.ºs 4, 6 (vigor 2026-06-30). Start of physical
execution is proven by a non-advance payment request (or, for unit-cost-only operations, a dated
georeferenced photo / other proof) by the start deadline. -/
def startProven (deadline proof : Date) (isAdvance unitCostOnly isPhotoOrOther : Bool) : Bool :=
  decide (proof ≤ deadline) && !isAdvance && (!isPhotoOrOther || unitCostOnly)

/-- Source: Portaria 124/2025 [decreto] art. 17 n.º 2 f), n.º 4 (vigor 2026-06-30). Non-interruption: the
gaps between successive non-advance proofs never exceed 90 consecutive days (or the extended period). -/
def noInterruption (gaps : List Nat) (allowed : Nat := 90) : Bool :=
  gaps.all (fun g => decide (g ≤ max 90 allowed))

/-- Execution of drilling, fertilisation, pH correction and irrigation must be notified at least
three business days in advance: three from the day of the notice, which counts, to the eve of the
execution («com uma antecedência mínima de três dias úteis»).

Source: Portaria 124/2025 [decreto] art. 17 n.º 2 h) (vigor 2026-06-30); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def noticeOk (C : Cal) (notice execution : Nat) : Bool :=
  decide (addC C.biz (notice - 1) 3 < execution)

/-- For an execution on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is
in time. -/
example :
    let execution := Date.toDays ⟨2026, 3, 18⟩
    noticeOk pt (Date.toDays ⟨2026, 3, 15⟩) execution = false ∧
    noticeOk pt (Date.toDays ⟨2026, 3, 13⟩) execution = true := by decide +kernel

/-- Source: Portaria 124/2025 [decreto] art. 17 n.ºs 5, 7 (vigor 2026-06-30). Ground for revoking the
approval: breach of n.º 2 a) or f), or of the art. 18 execution deadlines. -/
def revocationGround (breachA breachF executionLate : Bool) : Bool :=
  breachA || breachF || executionLate

/-! ## art. 20–21 — payment requests -/

inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 124/2025 [decreto] art. 20 n.ºs 3, 11 (vigor 2026-06-30). Only transfer, debit or
cheque on the operation's account; not applicable to unit-cost-only projects. -/
def payMeansAccepted (unitCostOnly : Bool) (m : PayMeans) : Bool :=
  unitCostOnly || m = .transfer || m = .debit || m = .cheque

/-- Source: Portaria 124/2025 [decreto] art. 20 n.º 4 (vigor 2026-06-30). Advance of at most 50 % of the
approved public expenditure, against a guarantee of 100 % of the advance. -/
def advanceAllowed (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 124/2025 [decreto] art. 20 n.º 5 (vigor 2026-06-30). Proportional regularisation of
the advance in each payment request. -/
def advanceOffset (advance approvedPublic claimed : Cents) : Cents :=
  if approvedPublic = 0 then 0 else advance * claimed / approvedPublic

/-- Source: Portaria 124/2025 [decreto] art. 20 n.º 6 (vigor 2026-06-30). Each payment request is at least
10 % of the approved public expenditure. -/
def requestMinOk (approvedPublic claim : Cents) : Bool := decide (approvedPublic ≤ 10 * claim)

/-- Source: Portaria 124/2025 [decreto] art. 20 n.º 7 (vigor 2026-06-30). Intercalary requests within 90
consecutive days of the liquidation of the previous one. -/
def intercalaryTimely (prevLiquidation submission : Date) : Bool :=
  decide (submission ≤ prevLiquidation.addDays 90)

/-- Source: Portaria 124/2025 [decreto] art. 20 n.ºs 8, 9, 15 (vigor 2026-06-30). Last request within 90
consecutive days of conclusion (extendable by IFAP), and in the calendar year of PEPAC closure no later
than six months before the closure date. -/
def lastRequestTimely (conclusion submission closure : Date) (extendedTo : Option Date) : Bool :=
  decide (submission ≤ later (conclusion.addDays 90) (extendedTo.getD (conclusion.addDays 90))) &&
  (submission.y != closure.y || decide (submission ≤ sixMonthsBefore closure))

/-- Source: Portaria 124/2025 [decreto] art. 21 n.º 1 (vigor 1900-01-01). IFAP opinion on a payment
request within 45 dias úteis of its submission. -/
def paymentOpinionDeadline (C : Cal) (submission : Nat) : Nat := addC C.biz submission 45

/-- Source: Portaria 124/2025 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Failure to deliver requested
elements is a ground for not approving the request. -/
def requestApprovable (elementsRequested elementsDelivered : Bool) : Bool :=
  !elementsRequested || elementsDelivered

/-! ## art. 24 — reductions -/

/-- Source: Portaria 124/2025 [decreto] art. 24 n.ºs 3–4 (vigor 1900-01-01). If declared exceeds validated
by more than 10 % (of the validated amount, main reading), the support is cut to the validated amount and
by the difference again, never below 0. -/
def payable (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > validated then max 0 (validated - (declared - validated))
  else validated

/-- art. 24 n.º 3 with the 10 % measured on the declared amount (alternative reading). -/
def payableDeclBase (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > declared then max 0 (validated - (declared - validated))
  else validated

/-- Source: Portaria 124/2025 [decreto] art. 24 n.ºs 2, 4 (vigor 1900-01-01). The anexo III and n.º 3
reductions together never exceed the whole support. -/
def afterAllReductions (support : Cents) (reductions : List Cents) : Cents :=
  max 0 (support - reductions.foldl (· + ·) 0)

/-! ## Theorems -/

/-- Finding (art. 3 p)–q); depends on the reading): if «atividade agrícola» is current cultivation,
an active-SIP agricultural surface that stopped 1–4 years ago is neither agricultural nor
non-agricultural land, so no afforestation type applies. If it includes keeping the surface fit for
cultivation, land kept in that state is still agricultural land. -/
theorem recently_abandoned_land_gap (y ys : Nat) (uw : Bool) (h1 : 1 ≤ y) (h2 : y < 5)
    (hf : uw = false ∨ ys < 10) :
    let l : Land := ⟨true, false, y, uw, ys⟩
    terrasAgricolas l = false ∧ terrasNaoAgricolas l = false ∧
    ∀ fi nr, afforestationKind l fi nr = none := by
  intro l
  have ha : terrasAgricolas l = false := by
    simp [l, terrasAgricolas]; omega
  have hn : terrasNaoAgricolas l = false := by
    rcases hf with hf | hf <;> simp [l, terrasNaoAgricolas, hf] <;> omega
  refine ⟨ha, hn, fun fi nr => ?_⟩
  cases fi <;> simp [afforestationKind, ha, hn]

/-- art. 9 n.º 5: a 60 ha agricultural afforestation of a single species split by a 15 m road into two
30 ha blocks fails the species-mix rule if the blocks count together (art. 3 a) "contíguas"), and passes
if "contínuas" means uninterrupted (each block 30 ha). -/
theorem continuous_vs_contiguous :
    contiguousGap 1500 = true ∧
    speciesMixOk .terrasAgricolas 600000 true 0 [100000] = false ∧
    speciesMixOk .terrasAgricolas 300000 true 0 [100000] = true := by decide

/-- art. 8: the area test ignores infrastructure-only parcels — 0,4 ha of planting plus 1 ha of roads is
not eligible. -/
theorem infra_not_counted :
    areaOk [⟨4000, false, 0⟩, ⟨10000, true, 0⟩] = false ∧
    areaOk [⟨4000, false, 0⟩, ⟨1000, false, 2000⟩] = true := by decide

/-- art. 8 n.ºs 5–6: a permit issued on the 45th dia útil after the application deadline still counts;
one issued later does not, for every calendar. -/
theorem permit_late_issue (C : Cal) (a d : Nat) :
    permitOk C a (.requested (some d)) = true ↔ d ≤ addC C.biz a 45 := by
  simp [permitOk, opinionDeadline]

theorem seg_mono (lo hi : Int) {E E' : Int} (h : E ≤ E') : seg lo hi E ≤ seg lo hi E' := by
  unfold seg; omega

/-- art. 11 n.º 10: the progressive support never decreases with the eligible investment (no cliffs). -/
theorem support_mono (L : Rate) (hL : 0 ≤ L) {E E' : Cents} (h : E ≤ E') :
    supportX L E ≤ supportX L E' := by
  unfold supportX Rate Cents at *
  have h1 := Int.mul_le_mul_of_nonneg_left (seg_mono 0 25000000 h) hL
  have h2 := Int.mul_le_mul_of_nonneg_left (seg_mono 25000000 50000000 h)
    (show (0 : Int) ≤ max 0 (L - 10000) by omega)
  have h3 := Int.mul_le_mul_of_nonneg_left (show max 0 (E - 50000000) ≤ max 0 (E' - 50000000) by omega)
    (show (0 : Int) ≤ max 0 (L - 20000) by omega)
  omega

/-- art. 11 n.ºs 9–10: for a level of at least 20 p.p., the cut against the unreduced support is exactly
10 p.p. of the 250–500 k€ bracket plus 20 p.p. of the part above 500 k€. -/
theorem reduction_exact (L : Rate) (E : Cents) (hL : 20000 ≤ L) (hE : 0 ≤ E) :
    L * E - supportX L E =
      10000 * seg 25000000 50000000 E + 20000 * max 0 (E - 50000000) := by
  unfold supportX Rate Cents at *
  have e1 : max 0 (L - 10000) = L - 10000 := by omega
  have e2 : max 0 (L - 20000) = L - 20000 := by omega
  have hs : E = seg 0 25000000 E + seg 25000000 50000000 E + max 0 (E - 50000000) := by
    unfold seg; omega
  rw [e1, e2]
  conv => lhs; arg 1; rw [hs]
  simp only [Int.mul_add, Int.sub_mul]
  omega

/-- art. 11 n.º 9 read alone would create a cliff: at a 50 % level, 250 000,01 € of investment would get
about 25 000 € less support than 250 000 €; under n.º 10 it gets slightly more. -/
theorem flat_reading_cliff :
    supportFlat 50000 25000000 = 1250000000000 ∧
    supportFlat 50000 25000001 = 1000000040000 ∧
    supportX 50000 25000001 = 1250000040000 := by decide

/-- art. 11 n.º 5: the cumulative cap never lets counted investment exceed it, and an excluded typology
is never cut. -/
theorem cap_respected (k : BenKind) (p c : Cents) :
    p + cappedEligible k p c false ≤ max p (cumulativeCap k) ∧ cappedEligible k p c true = c := by
  unfold cappedEligible Cents at *
  constructor <;> simp <;> omega

/-- art. 15: for every calendar, the opinion deadline precedes the decision deadline, and the
communication of a decision taken on the last day falls on the 65th dia útil. -/
theorem decision_timeline (C : Cal) (d : Nat) :
    opinionDeadline C d < decisionDeadline C d ∧
    communicationDeadline C (decisionDeadline C d) = addC C.biz d 65 := by
  refine ⟨addC_strict _ _ (by decide), ?_⟩
  unfold communicationDeadline decisionDeadline
  rw [← addC_add]

/-- Sum of a list of amounts (left fold). -/
theorem foldl_add_shift (l : List Int) (a : Int) : l.foldl (· + ·) a = a + l.foldl (· + ·) 0 := by
  induction l generalizing a with
  | nil => simp
  | cons x xs ih => simp only [List.foldl_cons]; rw [ih (a + x), ih (0 + x)]; omega

theorem requests_lower (A : Int) (l : List Int) (h : ∀ x ∈ l, A ≤ 10 * x) :
    (l.length : Int) * A ≤ 10 * l.foldl (· + ·) 0 := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    have ih' := ih (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, List.foldl_cons]
    rw [foldl_add_shift xs (0 + x)]
    push_cast
    simp only [Int.add_mul, Int.one_mul]
    omega

/-- art. 20 n.º 6: if every request is at least 10 % of the approved public expenditure and they never sum
above it, there are at most 10 requests. -/
theorem at_most_ten_requests (A : Cents) (hA : 0 < A) (l : List Cents)
    (hmin : ∀ x ∈ l, requestMinOk A x = true) (hsum : l.foldl (· + ·) 0 ≤ A) : l.length ≤ 10 := by
  have h := requests_lower A l (fun x hx => by simpa [requestMinOk] using hmin x hx)
  have h2 : (l.length : Int) * A ≤ 10 * A := by unfold Cents at *; omega
  have h3 : (l.length : Int) ≤ 10 := Int.le_of_mul_le_mul_right h2 hA
  omega

/-- art. 17 n.º 2 f) with art. 20 n.º 6: with at most 10 requests (9 gaps) each ≤ 90 days apart, the first
and last request are at most 810 days apart. -/
theorem cadence_span (gaps : List Nat) (hlen : gaps.length ≤ 9) (h : noInterruption gaps = true) :
    gaps.foldl (· + ·) 0 ≤ 810 := by
  have key : ∀ (g : List Nat) (a : Nat), (∀ x ∈ g, x ≤ 90) →
      g.foldl (· + ·) a ≤ a + 90 * g.length := by
    intro g
    induction g with
    | nil => intro a _; simp
    | cons x xs ih =>
      intro a hg
      have hx := hg x (by simp)
      have := ih (a + x) (fun y hy => hg y (by simp [hy]))
      simp only [List.foldl_cons, List.length_cons]
      omega
  have hall : ∀ x ∈ gaps, x ≤ 90 := by
    intro x hx
    have := List.all_eq_true.mp h x hx
    simpa using this
  have := key gaps 0 hall
  omega

/-- art. 20 n.º 15: if the operation is concluded later than six months before closure, a last request in
the closing year is never timely, whatever extension IFAP grants under n.º 9. -/
theorem closing_year_bars_late_conclusion (conclusion submission closure : Date)
    (ext : Option Date) (h1 : sixMonthsBefore closure < conclusion) (h2 : conclusion ≤ submission)
    (hy : submission.y = closure.y) :
    lastRequestTimely conclusion submission closure ext = false := by
  have hk : (sixMonthsBefore closure).key < submission.key := Nat.lt_of_lt_of_le h1 h2
  have hn : ¬ submission ≤ sixMonthsBefore closure := fun h => Nat.lt_irrefl _ (Nat.lt_of_le_of_lt h hk)
  simp [lastRequestTimely, hy, hn]

/-- art. 24 cliff: a difference of exactly 10 % (floored) costs nothing; one cent more removes the
difference a second time. -/
theorem reduction_cliff (v : Cents) (hv : 0 < v) :
    payable (v + v / 10) v = v ∧ payable (v + v / 10 + 1) v = v - v / 10 - 1 := by
  unfold payable Cents at *
  constructor
  · rw [if_neg (by omega)]
  · rw [if_pos (by omega)]; omega

/-- art. 24: declaring more never increases the payment, and the payment stays within [0, validated]. -/
theorem payable_props (d d' v : Cents) (hv : 0 ≤ v) (h : d ≤ d') :
    payable d' v ≤ payable d v ∧ 0 ≤ payable d v ∧ payable d v ≤ v := by
  unfold payable Cents at *
  refine ⟨?_, ?_, ?_⟩ <;> split <;> (try split) <;> omega

/-- art. 24: the two readings of the 10 % base differ (declared 111 €, validated 100 €). -/
theorem reduction_base_readings_differ :
    payable 11100 10000 = 8900 ∧ payableDeclBase 11100 10000 = 10000 := by decide

end Law.Acts.Portaria_124_2025.P007
