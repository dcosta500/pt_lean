import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# Varios — batch 1800: DL 340/2007 art. 2 (amendments to the quarry regime, DL 270/2001)

## Article formalized
The DB holds the whole of DL 340/2007 art. 2 as one fragment: the new wording of some forty articles of
DL 270/2001 (quarries, "pedreiras") plus annexes I–VI. Every definition below cites that single fragment
(`DL 340/2007 [decreto] art. 2`) and names, in its docstring, the article of DL 270/2001 whose new
wording it encodes. Formalized:
* art. 7 n.ºs 3–4 (expropriation: tender, unless an adjacent licensed explorer exists);
* art. 9 n.ºs 2, 3, 5, 6 (who issues the location certificate, AIA exemption, 30-day tacit favourable opinion
  only in captive/reserve/PDM extractive areas, two-year lapse);
* art. 10 n.º 4 (prospecting licence: one year, one extension of one year, requested 30 days in advance);
* art. 11 n.ºs 2, 5 (licensing entity by class; ministerial homologation for class 1);
* art. 18 n.º 1 b), c), g), h) (cessation of the owner–explorer contract: 2 years / 1 year / 2 years);
* art. 21 n.ºs 3–5 (prospecting licence procedure: 30 + 20 days, tacit approval, 30 days for conditions);
* art. 23 n.º 4 (8 days to notify an extension decision);
* art. 28 n.ºs 3, 4, 7, 8 (exploitation licence: 80-day decision period, 10 days to ask for missing
  elements with suspension, the DRE route 20 + 40 + 20 and the câmara route 10 + 40 + 20, pareceres 20 days);
* art. 29 n.ºs 1, 3 (20 days to accept, caução period ≤ 6 months, 180 days for the triennial programme);
* art. 31 n.ºs 1, 2, 4, 6, 8 (vistoria at 180 days, triennial vistoria for classes 1–3 and integrated
  class 4, 15 days' convocation, 30 days to communicate the auto);
* art. 34 n.º 2, art. 35 n.ºs 4–5, art. 36 n.º 4 (mere prior communication for expansions ≤ 30 % / 25 ha,
  20-day tacit non-opposition; integrated project signed by ≥ 50 % of explorers);
* art. 42 n.ºs 2, 5, 6, 7 (technical director: speciality, workload cap 3 class 1 / 9 class 2, full-time
  technician thresholds, class 3/4 alternative of 5 years' experience);
* art. 44 n.º 1 b) (2 m strip), art. 48 n.º 1 (48 hours), art. 50 n.ºs 1, 3 (abandonment, two years,
  30 days), art. 51 n.ºs 1–2 (end of April), art. 52 n.ºs 4, 5, 7, 8 (caução formulas a)–c), class 4 and
  missing information → method c), 90 days to restore, 3 years above 250 000 €);
* art. 59 n.ºs 1–7, 9 (coima frames, natural-person cap 3 740,98 €, environmental classes under
  Lei 50/2006 via `Law.Coimas.Ambiente`, publicity above half the abstract maximum);
* art. 60 n.º 3 (accessory sanctions ≤ 2 years);
* annex I (field works in prospecting: trench 30 × 6 × 1 m, samples ≤ 10 t, exceptional face 5 × 10 × 10 m).

Outside the batch, read from the DB in this session and defined locally with their own `Source:` line:
DL 270/2001 [decreto] art. 18 n.º 1 a), art. 29 n.º 4, art. 50 n.º 1 a) (all vigor 2007-10-13).
Also read (not encoded): art. 10-A (classes 3 and 4 are open-pit by definition; underground quarries are
class 1 or 2, so art. 11 n.º 2 has no gap for underground class 3/4).

## Modelling choices and readings
* Periods in days ("no prazo de N dias", no "úteis") are counted on day numbers (`Nat`, e.g.
  `Law.Date.toDays`): trigger + N. Months/years use `Law.Prazos.addMonths` (CC 279 c)).
* Money in cents (ℕ); areas in m²; lengths in cm; masses in kg; hours as hour numbers.
* Art. 35 n.º 5 / 36 n.º 4: "não se verifique ampliação superior a 30 % …, ou uma área final de
  ampliação superior a 25 ha" is read as "neither exceeds" (`smallMergeExpansion`); the disjunctive
  reading is `smallMergeExpansionOr`, and `merge_readings_differ` gives a case where they part. "Área final"
  is read as the final total area (licensed + expansion).
* Art. 42 n.º 6: "mais de 70 m de profundidade" is read as applying to every quarry, "extracção de
  75 000 t" (no "mais de") as ≥ 75 000 t of ornamental rock.
* Art. 52 n.º 5: the formulas are kept exact by returning `X · Atl` (a) and `X · Vtex` (b); the law
  states no rounding.
* Facts left to judgment (adequacy, idoneidade, "motivo justificado", technical inviability) are `Bool`
  inputs.

## Findings
None.

## Notes (not findings)
* Art. 11 n.º 2: an open-pit class 3/4 quarry in a captive or reserve area falls under both a) (câmara)
  and b) ii) (DRE) (`licensing_overlap`); b) ii) is naturally read as the special rule. Every case has a
  licensing entity (`licensing_total`).
* Art. 18 n.º 1 a) (unchanged; contract ceases if no prospecting licence is requested within one year)
  read literally cuts short the two-year window that the new b) gives when no prospecting licence is
  requested (`art18_a_preempts_b_literal`). Art. 13 a) ("quando prevista") shows prospecting is optional,
  so a) is read as applying only where prospecting is planned; under that reading there is no conflict.
* Art. 28: the DRE route 20 + 40 + 20 days is exactly the 80-day decision period of n.º 3 and the câmara
  route takes 70 (`dre_route_fits`, `camara_route_fits`); but the pareceres of n.º 7 c) / n.º 8 c) may be
  requested at any time "no decurso do prazo" of b), and if requested late they run up to 20 days past
  it, so the 80 days hold only if they are requested early enough (`late_pareceres_overrun`).
* Art. 31 n.º 8 exempts class 4 from n.º 2, which only covers classes 1–3 anyway; its effect is the
  exception (integrated projects) that brings class 4 in (`triennial_iff`).
* Art. 52: method b) does not depend on the recovered area (`methodB_mul`); method c) bonds the untouched
  area too and is never below a) when `C · Atl ≥ Ctrec` (`methodC_ge_methodA`). Art. 52 n.º 8 (3 years
  above 250 000 €) is a special rule to art. 29 n.º 1 (≤ 6 months).
* Art. 59: the muito grave frame for exploiting without approved PARP (n.º 5, Lei 50/2006) starts, for
  legal persons acting with dolo, above the maximum for exploiting with no licence (n.º 1)
  (`no_parp_dolo_above_unlicensed`); unlicensed exploitation also lacks an approved PARP, so both apply in
  concurso, not a loophole. Every art. 59 frame is non-empty under the n.º 4 cap (`frames_nonempty`).
* Annex II (defence-zone distances) and annex VI (plan contents) are "(ver documento original)" in the
  DB: the art. 4 distances are not formalized.

## Left out
Definitions (art. 2), art. 3 (captive-area portaria), arts. 5 n.º 3, 20, 22, 25, 26, 27, 30, 32, 33, 37–41,
43, 45–47, 49, 54, 56–58, 61–67 and annexes III–IV: procedure, competence or contents with no decidable
condition; art. 13 a) (minimum contract period, unchanged in substance).
-/

namespace Law.Acts.Varios.P1800

open Law Law.Prazos

/-! ## Common types -/

inductive QClass | c1 | c2 | c3 | c4 deriving DecidableEq, Repr

inductive Entity | camara | dre | parpEntity deriving DecidableEq, Repr

/-- The act (if any) was not done by `deadline`, and `now` is past the deadline. -/
def missed (deadline now : Date) (done : Option Date) : Bool :=
  decide (deadline < now) && match done with
    | some d => decide (deadline < d)
    | none => true

/-! ## Art. 7 — expropriation -/

inductive ExpropriationOutcome | publicTender | adjacentExplorer deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 7 n.ºs 3–4: expropriation for
third parties leads to a tender, unless a licensed explorer already exists in an adjacent area, in whose
favour the expropriation is made. -/
def expropriationOutcome (adjacentLicensedExplorer : Bool) : ExpropriationOutcome :=
  if adjacentLicensedExplorer then .adjacentExplorer else .publicTender

/-! ## Art. 9 — location certificate -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 9 n.º 2: the câmara issues the
location opinion when the area is in a captive or reserve area or in PDM extractive space; otherwise the
entity competent for the PARP. -/
def locationIssuer (specialArea : Bool) : Entity := if specialArea then .camara else .parpEntity

inductive DIA | favourable | conditional | unfavourable deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 9 n.º 3: projects subject to
AIA with a favourable or conditionally favourable DIA need no location certificate. -/
def needsLocationCertificate (aia : Bool) (dia : Option DIA) : Bool :=
  !(aia && (dia == some .favourable || dia == some .conditional))

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 9 n.º 5: certificate within 30
days of the request; silence counts as favourable only in captive/reserve/PDM extractive areas. -/
def locationTacitFavourable (specialArea answered : Bool) (requested now : Nat) : Bool :=
  specialArea && !answered && decide (requested + 30 < now)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 9 n.º 6: the certificate lapses
when the licence is refused, or two years after issue if no licence has been requested by then. -/
def locationCertificateEffective (issued now : Date) (licenceRequested : Option Date)
    (licenceRefused : Bool) : Bool :=
  !licenceRefused && !missed (addMonths issued 24) now licenceRequested

theorem certificate_survives_if_requested (issued now r : Date) (h : r ≤ addMonths issued 24) :
    locationCertificateEffective issued now (some r) false = true := by
  have : ¬ (addMonths issued 24 < r) := Nat.not_lt.mpr h
  simp [locationCertificateEffective, missed, this]

/-! ## Art. 10 — prospecting licence -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 10 n.º 4: prospecting licence
valid at most one year from grant, extendable once by an equal period. -/
def prospectingExpiry (granted : Date) (extended : Bool) : Date :=
  if extended then addMonths (addMonths granted 12) 12 else addMonths granted 12

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 10 n.º 4: the extension is
requested by the holder at least 30 days before the end of the initial year; only one extension. -/
def extensionAdmissible (initialEnd request : Nat) (alreadyExtended : Bool) : Bool :=
  !alreadyExtended && decide (request + 30 ≤ initialEnd)

/-! ## Art. 11 — licensing entity -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 11 n.º 2: câmara for (open-pit)
classes 3 and 4; DRE for classes 1 and 2 and for quarries in captive or reserve areas. -/
def licensingEntities (c : QClass) (captiveOrReserve : Bool) : List Entity :=
  (if c == .c3 || c == .c4 then [Entity.camara] else []) ++
  (if c == .c1 || c == .c2 || captiveOrReserve then [Entity.dre] else [])

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 11 n.º 5: decisions on class 1
exploitation licences need ministerial homologation. -/
def needsHomologation (c : QClass) : Bool := c == .c1

theorem licensing_total : ∀ c b, licensingEntities c b ≠ [] := by
  intro c b; cases c <;> cases b <;> decide

theorem licensing_overlap : ∀ c b,
    (licensingEntities c b).length = 2 ↔ ((c = .c3 ∨ c = .c4) ∧ b = true) := by
  intro c b; cases c <;> cases b <;> decide

/-! ## Art. 18 — cessation of the contract -/

/-- Source: DL 270/2001 [decreto] art. 18 n.º 1 a) (vigor 2007-10-13). The contract ceases if the prospecting
licence is not requested within one year of the contract. -/
def ceasesA (signed now : Date) (prospectingRequested : Option Date) : Bool :=
  missed (addMonths signed 12) now prospectingRequested

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 18 n.º 1 b): with no prospecting
request, the contract ceases if the exploitation licence is not requested within two years. -/
def ceasesB (signed now : Date) (prospectingRequested exploitationRequested : Option Date) : Bool :=
  prospectingRequested.isNone && missed (addMonths signed 24) now exploitationRequested

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 18 n.º 1 c): the contract ceases
if the prospecting-licence holder does not request the exploitation licence within one year of the end of
the prospecting licence. -/
def ceasesC (prospectingEnd now : Date) (exploitationRequested : Option Date) : Bool :=
  missed (addMonths prospectingEnd 12) now exploitationRequested

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 18 n.º 1 g)–h): after an inter
vivos or mortis causa transfer (or extinction of the legal person), the contract ceases if the transferee
does not request transfer of the licence within two years, or (g) if the transfer is refused. -/
def ceasesTransfer (transfer now : Date) (licenceTransferRequested : Option Date)
    (interVivos refused : Bool) : Bool :=
  missed (addMonths transfer 24) now licenceTransferRequested || (interVivos && refused)

/-- Literally, a) ends a contract with no prospecting request after one year, although b) allows the
exploitation licence to be requested up to two years: here it is requested at 18 months. -/
theorem art18_a_preempts_b_literal :
    ceasesA ⟨2010, 1, 1⟩ ⟨2011, 3, 1⟩ none = true ∧
    ceasesB ⟨2010, 1, 1⟩ ⟨2011, 9, 1⟩ none (some ⟨2011, 7, 1⟩) = false := by decide

/-! ## Art. 21 / 23 — prospecting licence procedure -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 21 n.º 3: PARP entity and câmara
give their opinion within 30 days of receipt; silence = favourable. -/
def prospectingOpinionFavourable (received now : Nat) (answer : Option Bool) : Bool :=
  match answer with
  | some a => a
  | none => decide (received + 30 < now)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 21 n.ºs 4–5: decision within
20 days after the opinion period ends; silence = favourable decision, and conditions may still be imposed
within 30 days after that. Returns (decision deadline, conditions deadline). -/
def prospectingDeadlines (received : Nat) : Nat × Nat :=
  (received + 30 + 20, received + 30 + 20 + 30)

def prospectingTacitApproval (received now : Nat) (decided : Bool) : Bool :=
  !decided && decide ((prospectingDeadlines received).1 < now)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 23 n.º 4: within 8 days of the
decision (or tacit approval) on an extension, the licensing entity informs PARP entity, câmara and DGEG. -/
def extensionNoticeDeadline (decision : Nat) : Nat := decision + 8

/-! ## Art. 28 — exploitation licence procedure -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 28 n.ºs 3–4, 9: decision within
80 days of the request, plus the days suspended waiting for missing elements (requested within 10 days) or
for the DIA. -/
def exploitationDecisionDeadline (filed suspendedDays : Nat) : Nat := filed + 80 + suspendedDays

def missingElementsRequestTimely (filed request : Nat) : Bool := decide (request ≤ filed + 10)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 28 n.º 7 a)–d): DRE route.
`a` = days to forward to the PARP entity (≤ 20), `b` = PARP entity's answer (≤ 40), `p` = day within b's
period at which the pareceres are requested, then 20 days for them (c), `d` = DRE decision (≤ 20). End day. -/
def dreRouteEnd (filed a b p d : Nat) : Nat := filed + a + max b (p + 20) + d

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 28 n.º 8 a)–d): câmara route,
10 days to forward, 40 for DRE and PARP entity, pareceres of ARS and ACT within 20 days, 20 days to decide. -/
def camaraRouteEnd (filed a b p d : Nat) : Nat := filed + a + max b (p + 20) + d

theorem dre_route_fits (filed a b p d : Nat) (ha : a ≤ 20) (hb : b ≤ 40) (hp : p ≤ 20) (hd : d ≤ 20) :
    dreRouteEnd filed a b p d ≤ exploitationDecisionDeadline filed 0 := by
  unfold dreRouteEnd exploitationDecisionDeadline; omega

theorem camara_route_fits (filed a b p d : Nat) (ha : a ≤ 10) (hb : b ≤ 40) (hp : p ≤ 20) (hd : d ≤ 20) :
    camaraRouteEnd filed a b p d + 10 ≤ exploitationDecisionDeadline filed 0 := by
  unfold camaraRouteEnd exploitationDecisionDeadline; omega

/-- Pareceres requested on the last day of b)'s 40-day window push the DRE route to 100 days. -/
theorem late_pareceres_overrun (filed : Nat) :
    dreRouteEnd filed 20 40 40 20 = exploitationDecisionDeadline filed 0 + 20 := by
  unfold dreRouteEnd exploitationDecisionDeadline; omega

/-! ## Art. 29 — grant of the licence -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 29 n.º 1: acceptance within 20
days; the caução period fixed in the notification cannot exceed six months. -/
def caucaoPeriodValid (notified fixedEnd : Date) : Bool := decide (fixedEnd ≤ addMonths notified 6)

/-- Source: DL 270/2001 [decreto] art. 29 n.º 4 (vigor 2007-10-13). Failure to accept (20 days) or to give the
caução in time amounts to refusal of the licence by the applicant. -/
def applicantRefuses (notified : Nat) (accepted : Option Nat) (caucaoInTime : Bool) : Bool :=
  (match accepted with
   | some d => decide (notified + 20 < d)
   | none => true) || !caucaoInTime

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 29 n.º 3: triennial programme
delivered within 180 days of the notice of grant. -/
def triennialProgrammeDeadline (granted : Nat) : Nat := granted + 180

/-! ## Art. 31 — vistorias -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 31 n.ºs 2, 8: classes 1–3 have a
vistoria every three years from the licence; class 4 only when part of an integrated project. -/
def triennialVistoriaRequired (c : QClass) (integrated : Bool) : Bool :=
  match c with
  | .c4 => integrated
  | _ => true

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 31 n.ºs 1–2: optional vistoria
180 days after grant; the k-th triennial vistoria (k ≥ 1) is due 3k years after grant. -/
def optionalVistoriaDay (granted : Nat) : Nat := granted + 180

def triennialVistoriaDate (granted : Date) (k : Nat) : Date := addMonths granted (36 * k)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 31 n.ºs 4, 6: the plan-of-lavra
and PARP entities are convened at least 15 days ahead; the auto is communicated within 30 days. -/
def convocationTimely (convened vistoria : Nat) : Bool := decide (convened + 15 ≤ vistoria)

def autoCommunicationDeadline (vistoria : Nat) : Nat := vistoria + 30

theorem triennial_iff : ∀ c i, triennialVistoriaRequired c i = true ↔ (c ≠ .c4 ∨ i = true) := by
  intro c i; cases c <;> cases i <;> decide

/-! ## Arts. 34–36 — expansions, integrated projects, mergers -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 34 n.º 2: for an expansion of at
most 30 % of the quarry area, with recovery of an equivalent explored area already done, mere prior
communication suffices (areas in m²). -/
def smallExpansion (area expansion recovered : Nat) : Bool :=
  decide (100 * expansion ≤ 30 * area) && decide (expansion ≤ recovered)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 35 n.º 5 and art. 36 n.º 4:
mere prior communication when the expansion does not exceed 30 % of the licensed areas nor gives a final
area above 25 ha (250 000 m²) — conjunctive reading. -/
def smallMergeExpansion (licensed expansion : Nat) : Bool :=
  decide (100 * expansion ≤ 30 * licensed) && decide (licensed + expansion ≤ 250000)

/-- Disjunctive reading of the same words. -/
def smallMergeExpansionOr (licensed expansion : Nat) : Bool :=
  decide (100 * expansion ≤ 30 * licensed) || decide (licensed + expansion ≤ 250000)

theorem merge_readings_differ :
    smallMergeExpansion 1000000 200000 = false ∧ smallMergeExpansionOr 1000000 200000 = true := by decide

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 arts. 34 n.º 2, 35 n.º 5, 36 n.º 4:
câmara and PARP entity have 20 days; silence = no opposition to the location. -/
def communicationNoOpposition (communicated now : Nat) (opposed : Bool) : Bool :=
  !opposed && decide (communicated + 20 < now)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 35 n.º 4: the integrated project
is signed by the public entities and by at least 50 % of the explorers. -/
def integratedProjectSigned (publicAllSigned : Bool) (signed total : Nat) : Bool :=
  publicAllSigned && decide (total ≤ 2 * signed)

/-! ## Art. 42 — technical direction -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 42 n.º 2: adequate speciality =
degree in mining, geological or geotechnical engineering, or a related technical degree complemented by
specific training or proven operational experience of at least five years. -/
def adequateSpeciality (minesGeo relatedDegree extraTraining : Bool) (experienceYears : Nat) : Bool :=
  minesGeo || (relatedDegree && (extraTraining || decide (5 ≤ experienceYears)))

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 42 n.º 5: unless the quarries
belong to the same company, a technical officer has at most 3 class 1 or 9 class 2 quarries, one class 1
counting as three class 2. -/
def workloadOk (sameCompany : Bool) (n1 n2 : Nat) : Bool := sameCompany || decide (3 * n1 + n2 ≤ 9)

theorem workload_pure (n : Nat) :
    (workloadOk false n 0 = true ↔ n ≤ 3) ∧ (workloadOk false 0 n = true ↔ n ≤ 9) := by
  simp [workloadOk]; omega

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 42 n.º 6: a full-time graduate
technician is needed above 450 000 t/year of industrial rock, above 70 m depth, or with 75 000 t of
ornamental rock (depth in cm, masses in t). -/
def needsFullTimeTechnician (industrialT depthCm ornamentalT : Nat) : Bool :=
  decide (450000 < industrialT) || decide (7000 < depthCm) || decide (75000 ≤ ornamentalT)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 42 n.ºs 1, 7: the technical
officer has an adequate speciality, or, for classes 3 and 4 outside an integrated project, recognised
idoneidade and at least five years' experience in the sector. -/
def technicalOfficerQualified (c : QClass) (integrated adequate idoneo : Bool) (sectorYears : Nat) : Bool :=
  adequate || ((c == .c3 || c == .c4) && !integrated && idoneo && decide (5 ≤ sectorYears))

/-! ## Arts. 44, 48, 50, 51 -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 44 n.º 1 b): a strip at least
2 m wide (cm) around the top edge of the excavation free of soil. -/
def stripOk (widthCm : Nat) : Bool := decide (200 ≤ widthCm)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 48 n.º 1: archaeological finds
communicated within 48 hours (hour numbers). -/
def findNoticeTimely (foundHour noticeHour : Nat) : Bool := decide (noticeHour ≤ foundHour + 48)

/-- Source: DL 270/2001 [decreto] art. 50 n.º 1 a) (vigor 2007-10-13). Exception for a justified interruption,
recognised by the licensing entity (judgment input). -/
abbrev JustifiedInterruption := Bool

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 50 n.º 1: abandonment when
declared, or when exploitation is interrupted, unless justified (a), the interruption is shown to be
shorter than two continuous years (b), or suspension was previously authorised (c). -/
def abandoned (declared : Bool) (interruptedSince : Option Date) (now : Date)
    (justified : JustifiedInterruption) (authorised : Bool) : Bool :=
  declared || match interruptedSince with
    | none => false
    | some s => !justified && !authorised && decide (addMonths s 24 ≤ now)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 50 n.º 3: 30 days to justify the
interruption or prove it lasted less than two years. -/
def interruptionReplyDeadline (notified : Nat) : Nat := notified + 30

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 51 n.ºs 1–2: statistical map
(DGEG) and technical report (licensing entity) for year `y − 1` by the end of April of year `y`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y, 4, 30⟩

/-! ## Art. 52 — caução -/

inductive Method | a | b | c deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.ºs 4–5: class 4 always
uses method c); so does a company not supplying the information needed; otherwise the method chosen. -/
def caucaoMethod (c : QClass) (infoSupplied : Bool) (chosen : Method) : Method :=
  if c == .c4 || !infoSupplied then .c else chosen

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.º 5 a):
X = Ctrec − (Ctrec / Atl)(Avg + Arec); returns X · Atl (cents · m²). -/
def methodAtimesAtl (ctrec atl avg arec : Int) : Int := ctrec * atl - ctrec * (avg + arec)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.º 5 b):
X = Ctrec − (Ctrec / Vtex)(Vtex − Vex); returns X · Vtex. -/
def methodBtimesVtex (ctrec vtex vex : Int) : Int := ctrec * vtex - ctrec * (vtex - vex)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.º 5 c): X = C · (Atl − Arec),
`C` the unit recovery cost (cents/m²). -/
def methodC (cUnit atl arec : Int) : Int := cUnit * (atl - arec)

theorem methodA_disturbed (ctrec atl avg arec : Int) :
    methodAtimesAtl ctrec atl avg arec = ctrec * (atl - avg - arec) := by
  unfold methodAtimesAtl; simp only [Int.mul_sub, Int.mul_add]; omega

theorem methodB_mul (ctrec vtex vex : Int) : methodBtimesVtex ctrec vtex vex = ctrec * vex := by
  unfold methodBtimesVtex; rw [Int.mul_sub]; omega

theorem methodC_ge_methodA (ctrec cUnit atl avg arec : Int) (hAvg : 0 ≤ avg) (hrec : arec ≤ atl)
    (hc : ctrec ≤ cUnit * atl) (hct : 0 ≤ ctrec) :
    methodAtimesAtl ctrec atl avg arec ≤ methodC cUnit atl arec * atl := by
  rw [methodA_disturbed]; unfold methodC
  have h1 : ctrec * (atl - avg - arec) ≤ ctrec * (atl - arec) :=
    Int.mul_le_mul_of_nonneg_left (by omega) hct
  have h2 : ctrec * (atl - arec) ≤ (cUnit * atl) * (atl - arec) :=
    Int.mul_le_mul_of_nonneg_right hc (by omega)
  have h3 : (cUnit * atl) * (atl - arec) = cUnit * (atl - arec) * atl := by
    rw [Int.mul_assoc, Int.mul_comm atl, ← Int.mul_assoc]
  omega

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.º 7: after a payment out of
the caução its initial value is restored within 90 days of notification. -/
def restoreDeadline (notified : Nat) : Nat := notified + 90

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 52 n.º 8 (with art. 29 n.º 1):
when the caução computed exceeds 250 000 €, the remainder may be given within three years; otherwise the
art. 29 n.º 1 period (≤ six months) applies. Returns the latest date. -/
def caucaoLatest (notified : Date) (amountCents : Nat) : Date :=
  if 25000000 < amountCents then addMonths notified 36 else addMonths notified 6

/-! ## Arts. 59–60 — contra-ordenações -/

open Law.Coimas.Ambiente (Grav Who Cul t15)

structure Frame59 where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

inductive Para | n1 | n2 | n3 deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 59 n.ºs 1–4 (cents): n.º 1
2 493,99–44 891,81 €; n.º 2 498,79–44 891,81 €; n.º 3 249,39–14 963,94 €; for natural persons the maximum is
3 740,98 € (n.º 4). -/
def frame59 (p : Para) (w : Who) : Frame59 :=
  let f : Frame59 := match p with
    | .n1 => ⟨249399, 4489181⟩
    | .n2 => ⟨49879, 4489181⟩
    | .n3 => ⟨24939, 1496394⟩
  match w with
  | .sing => ⟨f.lo, min f.hi 374098⟩
  | .col => f

theorem frames_nonempty : ∀ p w, (frame59 p w).lo ≤ (frame59 p w).hi := by
  intro p w; cases p <;> cases w <;> decide

inductive EnvOffence
  | noRecovery49n1 | noParp | unauthorisedAbandonment     -- n.º 5
  | defenceZones | parpConditions | prospectingSealing26n3  -- n.º 6
  | finds48 | closureNotice49n2                            -- n.º 7
  deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 59 n.ºs 5–7: environmental
offences classified muito grave / grave / leve under Lei 50/2006. -/
def envClass : EnvOffence → Grav
  | .noRecovery49n1 | .noParp | .unauthorisedAbandonment => .mg
  | .defenceZones | .parpConditions | .prospectingSealing26n3 => .grave
  | .finds48 | .closureNotice49n2 => .leve

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 59 n.º 9: conviction for a
muito grave or grave offence may be published when the concrete coima exceeds half the abstract maximum. -/
def publicityAllowed (o : EnvOffence) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  envClass o != .leve && decide ((t15 (envClass o) w c).hi < 2 * coima)

theorem no_parp_dolo_above_unlicensed :
    (frame59 .n1 .col).hi < (t15 (envClass .noParp) .col .dolo).lo := by decide

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 art. 60 n.º 3: the accessory sanctions
of n.º 1 c) and e) last at most two years from the final conviction. -/
def accessorySanctionLatestEnd (finalDecision : Date) : Date := addMonths finalDecision 24

/-! ## Annex I — field works in prospecting -/

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 annex I I) c)–d): trenches up to
30 m long, 6 m deep and 1 m wide at the base (cm); samples up to 10 t (kg). -/
def generalWorksOk (lengthCm depthCm baseWidthCm sampleKg : Nat) : Bool :=
  decide (lengthCm ≤ 3000) && decide (depthCm ≤ 600) && decide (baseWidthCm ≤ 100) &&
  decide (sampleKg ≤ 10000)

/-- Source: DL 340/2007 [decreto] art. 2 (vigor 1900-01-01). DL 270/2001 annex I II): a face (or two
perpendicular faces) of at most 5 m high, 10 m long and 10 m wide, only for ornamental or industrial rock
and when the general works are technically unviable. -/
def exceptionalFaceOk (generalUnviable ornamentalOrIndustrial : Bool) (hCm lCm wCm : Nat) : Bool :=
  generalUnviable && ornamentalOrIndustrial && decide (hCm ≤ 500) && decide (lCm ≤ 1000) &&
  decide (wCm ≤ 1000)

end Law.Acts.Varios.P1800
