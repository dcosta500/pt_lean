import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

/-!
# DL 5/2008 (wave-energy pilot zone), articles 4, 7, 15, 17, 25, 29, 31, 34, 35, 41, 43, 44, 47, 48

## Articles formalized
* 4 (zona piloto): offshore depth > 30 m, admission of other activities (n.º 2), extra connection corridors only
  when technically justified (n.º 4), review of the delimitation within 10 years with the reduced area bounded below
  by the area needed (n.º 5), map scale 1:100 000 (n.º 6).
* 7 (recepção de energia): RND up to 80 MW, RNT up to 250 MW; investment cost net of public funds, counted for
  tariffs after DGEG opinion and ERSE approval.
* 15 (servidões): ploughing/digging at most 50 cm, no trees or shrubs, no construction.
* 17 (arbitragem): 5 days to name an arbitrator, fallback to the Código das Expropriações, 30 days to start, and the
  decision rule of n.º 6 (majority, else mean of the two closest laudos, else the middle one).
* 25 (prazos): 35-year overall cap, demonstration 5 + 2, pre-commercial/commercial 25 + 2 × 5, request at the latest
  6 months before the end, conditions of n.º 5, cap by the concession term (n.º 6).
* 29 (pedido de licença): completeness of the application (n.ºs 2–3), 20-day opinion period with tacit favourable
  opinion (n.º 5), single request for information within 10 days (n.º 6) and its suspensive effect (n.º 7).
* 31 (concurso na sequência de requerimento): 30-day window after the second publication, tender if competitors
  appear, 10-day preference right of the first applicant.
* 34 (licença de estabelecimento): 10-day appraisal, 15-day issue period (from the last opinion or from the extra
  elements), caução of 10 % of the planned investment.
* 35 (vistoria): request ≥ 20 days before start of operation, 15 days' notice, the sequence of at most three
  vistorias (n.º 7) leading to licence (n.º 9) or revocation (n.º 8).
* 41 (contra-ordenações): the frames of n.º 1 a)–b), the Lei 50/2006 classes of n.ºs 2–3 (frames imported from
  `Law.Coimas.Ambiente`), the halving for negligence and attempt (n.º 4), publicity threshold of n.º 5.
* 43 (medidas cautelares): caução equal to the abstract maximum (n.º 1 c)), conditions as judgment inputs.
* 44 (produto das coimas): 60/10/10/10/10 split of the n.º 1 coimas.
* 47 (regime transitório): 25 MW pre-commercial expansion, no tender for procedures begun by 2006-12-31, one-year
  window to move into the zone, ranking by seniority, six months to adapt the titles under pain of lapse.
* 48 (remoção): removal obligation, 90-day order, self-help removal at the promoter's cost, recourse to the caução.

## Triaged
* 42 (competent entities by subject matter): organisational.

## Modelling choices and readings
* Money in cents (ℕ); art. 41 n.º 4 halving of 44 891,81 € is not exact, so art. 41/43 frames are kept in
  **half-cents**.  Lei 50/2006 frames come from `Law.Coimas.Ambiente.t15` (cents).
* Power in kW, depth in cm.  Periods in days are day numbers (`Date.toDays`); the act does not say how to count
  them, so no weekend/holiday rule is applied.  Periods in years/months use `Law.Prazos.addMonths` (CC art. 279 c)
  style, end on the corresponding day).
* Art. 25 durations in whole years; "apresentada até seis meses antes do termo" = the request is made at least six
  months before the end (months as a number).
* Art. 17 n.º 6: laudos are amounts in cents, the result in half-cents (mean of two laudos).  "Maioria" = at least
  two laudos coincide.
* Art. 35 n.º 2 "num prazo não superior a 30 dias" gives no start; the reference day is a parameter.
* Art. 41 n.º 4 is read (main reading) as applying to the n.º 1 frames; for n.ºs 2–3 the negligence frame of
  Lei 50/2006 is used.  The alternative reading (halve the Lei 50/2006 frame as well) is `envFrame false`.
* Art. 43 c) "limite máximo da coima abstractamente aplicável" = maximum of the art. 41 frame for the offence and
  culpa (after n.º 4).
* Judgment facts (viability, "tecnicamente justificado", "devidamente fundamentada", gravity) are `Bool` inputs.

## Findings
* Art. 29 n.º 7 says that the request for information «determina a suspensão do prazo previsto no
  n.º 4», but n.º 4 sets no period. The only period for the opinion is that of n.º 5, «no prazo
  máximo de 20 dias», so n.º 7 cites the wrong number. Only the wrong reference is claimed. The
  theorems compute the literal text, in which nothing is suspended: it differs from the corrected
  one exactly when a request was made and the promoter takes at least one day to answer
  (`art29_readings_differ_iff`), and would presume a favourable opinion while the entity still waits
  for the documents (`art29_n7_readings_differ_on_day_40_opinion`). Nobody would defend that effect.
* Art. 48 n.ºs 1 and 2: depends on the reading. n.º 1 obliges the promoters of *every* installation
  to remove it when the licence ends. The 90-day order of n.º 2 opens with «Para os efeitos
  previstos no número anterior» and refers to «todas as instalações e equipamentos referentes à
  demonstração do conceito». n.ºs 3–5 (self-help removal, costs, recourse to the caução) depend on
  that order.
  - n.º 2 covers only the demonstration of concept: for pre-commercial and commercial installations
    the obligation has no deadline, and the entity has no self-help or caução remedy under art. 48
    (`art48_selfhelp_only_demo`).
  - n.º 2 covers every installation of n.º 1, and the demonstration is only an example: the order
    and the remedies apply to all (`entityMayRemove false`, in the last part of the same theorem).
    No defect.

## Notes (not findings)
* Art. 25 n.º 6 refers to "o prazo máximo da concessão referida no artigo 5.º", but art. 5 fixes no term (n.º 5
  sends the bases to a decree-law); the term is a parameter.  `com_full_ext_hits_cap` / `alter_ext_blocked`: two
  5-year extensions bring a commercial licence to exactly 35 years, so after them the n.º 4 extension is barred by
  n.º 1 ("em caso algum").
* `art17_majority_subsumed`: the "maioria" limb of art. 17 n.º 6 is subsumed by the "two closest laudos" limb
  (two equal laudos are the closest pair, their mean is the common value); `art17_between`: the result always lies
  between the lowest and highest laudo.
* `art7_rnd_implies_rnt`: every power the RND must receive, the RNT must also receive; the act does not say which
  of the two connects a given project.
* Art. 35 n.º 8 revokes "a licença de exploração atribuída", although by n.º 9 that licence is issued only after a
  favourable vistoria; read as the licence de estabelecimento / pending licensing.
* `envFrame_readings_differ`: whether art. 41 n.º 4 also halves the Lei 50/2006 negligence frames changes every
  negligent n.º 2–3 offence; the main reading avoids double counting.  Tentativa for n.ºs 2–3 is left to Lei 50/2006
  under the main reading (`none`).
* Art. 44 does not cover the coimas of n.ºs 2–3 (Lei 50/2006 rules on destination apply); rounding is not stated.

## Left out
Art. 7 n.º 4 procedure beyond the approval condition, art. 29 n.ºs 4, 8, 9 (who is consulted), art. 34 n.ºs 3, 5
(content of the licence, extension of the installation period at discretion), art. 35 n.ºs 3, 5, 6 (content of
the vistoria), art. 41 n.º 6 and art. 43 n.º 2 (qualitative), art. 17 n.º 4 fallback content (Código das
Expropriações, not read).
-/

namespace Law.Acts.DL_5_2008.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul t15 Frame)

/-! ## Article 4 — the pilot zone -/

/-- Source: DL 5/2008 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Sea area qualifies only "em águas de profundidade
superior a 30 m" (depth in cm). -/
def offshoreDepthOk (depthCm : Nat) : Bool := depthCm > 3000

/-- Source: DL 5/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Another activity is admitted iff the managing entity
opines favourably, it is subordinate to energy production, and it is admitted under the water-use title regime. -/
def otherActivityAllowed (favourable subordinate admittedTURH : Bool) : Bool :=
  favourable && subordinate && admittedTURH

/-- Source: DL 5/2008 [decreto] art. 4 n.ºs 3–4 (vigor 1900-01-01). More than one connection corridor only when
technically justified. -/
def corridorsAllowed (n : Nat) (technicallyJustified : Bool) : Bool := n ≤ 1 || technicallyJustified

/-- Source: DL 5/2008 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Review of the delimitation "no prazo de 10 anos
após a sua constituição". -/
def reviewDeadline (constitution : Date) : Date := Law.Prazos.addMonths constitution 120

/-- Source: DL 5/2008 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The area may only be reduced, and must still include
the area needed or foreseeably needed for the licensed activities. -/
def reducedAreaOk (oldArea newArea needed : Nat) : Bool := needed ≤ newArea && newArea ≤ oldArea

/-- Source: DL 5/2008 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Map scale 1:100 000 (denominator). -/
def mapScaleDenominator : Nat := 100000

/-! ## Article 7 — reception of the energy -/

/-- Source: DL 5/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). RND concessionaire must build reception
infrastructure "para uma potência global até 80 MW" (kW). -/
def rndMustReceive (globalKW : Nat) : Bool := globalKW ≤ 80000

/-- Source: DL 5/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). RNT concessionaire: "até 250 MW" (kW). -/
def rntMustReceive (globalKW : Nat) : Bool := globalKW ≤ 250000

/-- Source: DL 5/2008 [decreto] art. 7 n.ºs 3–4 (vigor 1900-01-01). Cost borne by the concessionaire = investment
minus public-fund contributions; it counts for the network tariffs once DGEG has given its opinion and ERSE
approved the value. Returns `none` when not (yet) countable. -/
def tariffCost (investment publicFunds : Nat) (dgegOpinion erseApproved : Bool) : Option Nat :=
  if dgegOpinion && erseApproved then some (investment - publicFunds) else none

theorem art7_rnd_implies_rnt (p : Nat) (h : rndMustReceive p = true) : rntMustReceive p = true := by
  simp [rndMustReceive, rntMustReceive] at *; omega

/-! ## Article 15 — content of the servitudes -/

inductive LandUse
  | plough (depthCm : Nat)
  | plantTreesOrShrubs
  | construct
  | other
  deriving DecidableEq, Repr

/-- Source: DL 5/2008 [decreto] art. 15 a)–c) (vigor 1900-01-01). Under a servitude: no ploughing/digging deeper than
50 cm, no trees or shrubs, no construction of any kind. -/
def servitudePermits : LandUse → Bool
  | .plough d => d ≤ 50
  | .plantTreesOrShrubs => false
  | .construct => false
  | .other => true

/-! ## Article 17 — arbitration -/

/-- Source: DL 5/2008 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The owner names an arbitrator "no prazo de cinco
dias" from notification (day numbers). -/
def ownerArbitratorInTime (notifiedDay designatedDay : Nat) : Bool := designatedDay ≤ notifiedDay + 5

/-- Source: DL 5/2008 [decreto] art. 17 n.º 4 (vigor 1900-01-01). The designation passes to the Código das
Expropriações when the owner misses the 5 days or there is no agreement on the third arbitrator. -/
def designationByCodigoExpropriacoes (ownerInTime agreementOnThird : Bool) : Bool :=
  !ownerInTime || !agreementOnThird

/-- Source: DL 5/2008 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Work starts within 30 days of the nomination. -/
def arbitratorsStartInTime (nominationDay startDay : Nat) : Bool := startDay ≤ nominationDay + 30

def lo3 (a b c : Nat) : Nat := min a (min b c)
def hi3 (a b c : Nat) : Nat := max a (max b c)
def mid3 (a b c : Nat) : Nat := a + b + c - lo3 a b c - hi3 a b c

/-- Source: DL 5/2008 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Decision in **half-cents**: by majority (two
coinciding laudos); otherwise the mean of the two closest laudos, or the middle laudo when the differences are
equal. -/
def arbitralDecision2 (a b c : Nat) : Nat :=
  if a = b ∨ a = c then 2 * a
  else if b = c then 2 * b
  else
    let l := lo3 a b c; let m := mid3 a b c; let h := hi3 a b c
    if m - l < h - m then l + m
    else if h - m < m - l then m + h
    else 2 * m

/-- Without the majority limb: only "closest pair / middle laudo". -/
def closestPair2 (a b c : Nat) : Nat :=
  let l := lo3 a b c; let m := mid3 a b c; let h := hi3 a b c
  if m - l < h - m then l + m
  else if h - m < m - l then m + h
  else 2 * m

theorem art17_majority_subsumed (a b c : Nat) : arbitralDecision2 a b c = closestPair2 a b c := by
  simp only [arbitralDecision2, closestPair2, mid3, lo3, hi3, Nat.min_def, Nat.max_def]
  repeat' split
  all_goals omega

theorem art17_between (a b c : Nat) :
    2 * lo3 a b c ≤ arbitralDecision2 a b c ∧ arbitralDecision2 a b c ≤ 2 * hi3 a b c := by
  rw [art17_majority_subsumed]
  simp only [closestPair2, lo3, mid3, hi3, Nat.min_def, Nat.max_def]
  repeat' split
  all_goals omega

/-! ## Article 25 — validity of licences -/

inductive Regime | demo | preCom | com deriving DecidableEq, Repr

/-- Source: DL 5/2008 [decreto] art. 25 n.º 1 (vigor 1900-01-01). "não podendo em caso algum ser superior a 35
anos". -/
def overallCapYears : Nat := 35

/-- Source: DL 5/2008 [decreto] art. 25 n.ºs 2–3 (vigor 1900-01-01). Maximum base term (years): demonstration 5,
pre-commercial/commercial 25. -/
def baseMax : Regime → Nat | .demo => 5 | _ => 25

/-- Source: DL 5/2008 [decreto] art. 25 n.ºs 2–3 (vigor 1900-01-01). Extensions: demonstration one of 2 years;
pre-commercial/commercial two of 5 years. -/
def extLen : Regime → Nat | .demo => 2 | _ => 5
def extCount : Regime → Nat | .demo => 1 | _ => 2

/-- Source: DL 5/2008 [decreto] art. 25 n.ºs 2, 3, 5 (vigor 1900-01-01). The `k`-th extension may be granted iff
`k ≤ extCount`, the request is reasoned and made at least 6 months before the end, the conditions of the act are
met at the request date, and (pre-commercial/commercial) the DGEG opinion is favourable. -/
def extensionGrantable (r : Regime) (k monthsBeforeEnd : Nat) (reasoned conditionsMet dgegFavourable : Bool) :
    Bool :=
  decide (1 ≤ k ∧ k ≤ extCount r ∧ 6 ≤ monthsBeforeEnd) && reasoned && conditionsMet &&
    (r == .demo || dgegFavourable)

/-- Source: DL 5/2008 [decreto] art. 25 n.ºs 1–4, 6 (vigor 1900-01-01). Total term (base + `k` extensions + an
art. 25 n.º 4 alteration extension) is lawful iff base ≤ maximum, `k` ≤ allowed extensions, total ≤ 35 years and
the licence does not outlast the concession (`startYear + total ≤ concessionEndYear`). -/
def termLawful (r : Regime) (base k alterExt startYear concessionEndYear : Nat) : Bool :=
  let total := base + k * extLen r + alterExt
  decide (base ≤ baseMax r ∧ k ≤ extCount r ∧ total ≤ overallCapYears ∧ startYear + total ≤ concessionEndYear)

theorem demo_max_seven (base k a s e : Nat) (h : termLawful .demo base k a s e = true) (ha : a = 0) :
    base + k * extLen .demo ≤ 7 := by
  simp [termLawful, baseMax, extCount, extLen, overallCapYears] at h ⊢; subst ha
  obtain ⟨h1, h2, -⟩ := h; have : k * 2 ≤ 2 := by omega
  omega

theorem com_full_ext_hits_cap : baseMax .com + extCount .com * extLen .com = overallCapYears := by decide

theorem alter_ext_blocked (r : Regime) (hr : r ≠ .demo) (a s e : Nat) (ha : 0 < a) :
    termLawful r (baseMax r) (extCount r) a s e = false := by
  cases r <;> simp_all [termLawful, baseMax, extCount, extLen, overallCapYears] <;> omega

/-! ## Article 29 — application and consultations -/

/-- Source: DL 5/2008 [decreto] art. 29 n.ºs 2–3 (vigor 1900-01-01). Completeness of the application: elements a)–e),
f) (tax/social-security certificate, only if a permanent establishment was already shown, waived when consultation
is authorised), g), and the documents of n.º 3 a)–d). -/
structure Application where
  regime : Bool
  area : Bool
  workProgramme : Bool
  guarantees : Bool
  capacity : Bool
  permanentEstablishment : Bool
  certificate : Bool
  consultationAuthorised : Bool
  clusterElements : Bool
  electricalProject : Bool
  maritimeSignalling : Bool
  constructionProject : Bool
  environmentalStudy : Bool

def Application.complete (x : Application) : Bool :=
  x.regime && x.area && x.workProgramme && x.guarantees && x.capacity &&
  (!x.permanentEstablishment || x.certificate || x.consultationAuthorised) &&
  x.clusterElements && x.electricalProject && x.maritimeSignalling && x.constructionProject &&
  x.environmentalStudy

/-- Source: DL 5/2008 [decreto] art. 29 n.º 6 (vigor 1900-01-01). A consulted entity may ask the promoter for
information "no prazo máximo de 10 dias após a recepção", "por uma única vez". -/
def infoRequestValid (receiptDay requestDay priorRequests : Nat) : Bool :=
  requestDay ≤ receiptDay + 10 && priorRequests == 0

/-- Source: DL 5/2008 [decreto] art. 29 n.ºs 5, 7 (vigor 1900-01-01). Last day of the 20-day opinion period, counted
from the managing entity's request (day 0). `suspends` = whether the info request of n.º 6 suspends that period
(n.º 7 read as pointing to n.º 5); `suspLen` = days the promoter takes to answer. Literal reading: `suspends =
false` (n.º 4 has no period). -/
def opinionDeadline (suspends infoRequested : Bool) (suspLen : Nat) : Nat :=
  20 + (if suspends && infoRequested then suspLen else 0)

/-- Source: DL 5/2008 [decreto] art. 29 n.º 5 (vigor 1900-01-01). Opinion presumed favourable when not issued within
the period. -/
def presumedFavourable (suspends infoRequested : Bool) (suspLen : Nat) (issuedDay : Option Nat) : Bool :=
  match issuedDay with
  | none => true
  | some d => opinionDeadline suspends infoRequested suspLen < d

/-- Finding: art. 29 n.º 7 cites n.º 4 instead of n.º 5. The literal and the corrected text give
different deadlines exactly when a request was made and the answer took at least one day. -/
theorem art29_readings_differ_iff (req : Bool) (s : Nat) :
    opinionDeadline false req s ≠ opinionDeadline true req s ↔ req = true ∧ 0 < s := by
  cases req <;> simp [opinionDeadline] <;> omega

/-- Request on day 5, answer after 30 days, opinion on day 40: tacitly favourable if art. 29 n.º 7
is read with the wrong number, timely with the corrected one. Only the wrong reference is a finding;
that the 20 days keep running is not claimed. -/
theorem art29_n7_readings_differ_on_day_40_opinion :
    infoRequestValid 0 5 0 = true ∧ presumedFavourable false true 30 (some 40) = true ∧
      presumedFavourable true true 30 (some 40) = false := by decide

/-! ## Article 31 — tender following a request -/

/-- Source: DL 5/2008 [decreto] art. 31 n.ºs 2–4 (vigor 1900-01-01). Competing requests count if filed within 30 days
of the second publication; with none the initial request is decided, otherwise a tender opens. Returns `true` iff a
tender is required. -/
def tenderRequired (secondPubDay : Nat) (competitorDays : List Nat) : Bool :=
  competitorDays.any (fun d => secondPubDay ≤ d && d ≤ secondPubDay + 30)

/-- Source: DL 5/2008 [decreto] art. 31 n.º 5 (vigor 1900-01-01). The first applicant keeps the licence by
communicating, within 10 days of the notification of the selected proposal, that it accepts its conditions. -/
def firstApplicantPrevails (notifDay : Nat) (communication : Option Nat) : Bool :=
  match communication with
  | none => false
  | some d => notifDay ≤ d && d ≤ notifDay + 10

theorem art31_no_tender_without_competitors (s : Nat) : tenderRequired s [] = false := rfl

/-! ## Article 34 — licence of establishment -/

/-- Source: DL 5/2008 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Appraisal within 10 days of the last opinion. -/
def appraisalDeadline (lastOpinionDay : Nat) : Nat := lastOpinionDay + 10

/-- Source: DL 5/2008 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Licence issued within 15 days of the last opinion,
or of the receipt of the extra elements requested from the promoter. -/
def issueDeadline (lastOpinionDay : Nat) (extraReceivedDay : Option Nat) : Nat :=
  (extraReceivedDay.getD lastOpinionDay) + 15

/-- Source: DL 5/2008 [decreto] art. 34 n.º 4 (vigor 1900-01-01). Issue conditional on a first-demand bank guarantee
"no montante de 10 % dos investimentos previstos" (cents; `10 · caução ≥ investment`). -/
def caucaoSufficient (investment caucao : Nat) : Bool := investment ≤ 10 * caucao

/-! ## Article 35 — inspection (vistoria) -/

/-- Source: DL 5/2008 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Grid-connected: request "com o mínimo de 20 dias de
antecedência" of the planned start of operation. -/
def vistoriaRequestTimely (requestDay startDay : Nat) : Bool := requestDay + 20 ≤ startDay

/-- Source: DL 5/2008 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Not grid-connected: request "num prazo não superior
a 30 dias" (start not stated: parameter `refDay`). -/
def vistoriaRequestTimelyOffGrid (refDay requestDay : Nat) : Bool := requestDay ≤ refDay + 30

/-- Source: DL 5/2008 [decreto] art. 35 n.º 4 (vigor 1900-01-01). DGEG notifies date and hour "com a antecedência de
15 dias". -/
def vistoriaNoticeOk (notifDay vistoriaDay : Nat) : Bool := notifDay + 15 ≤ vistoriaDay

inductive VOutcome | licensed | pending | revoked deriving DecidableEq, Repr

/-- Source: DL 5/2008 [decreto] art. 35 n.ºs 7–9 (vigor 1900-01-01). Results of successive vistorias (`true` =
favourable): favourable → exploitation licence (n.º 9); after a failed vistoria a new one (n.º 7); after a second
failure a last one may be held (`lastHeld`), otherwise — and after a third failure — revocation (n.º 8). -/
def vistoriaOutcome (lastHeld : Bool) : List Bool → VOutcome
  | [] => .pending
  | true :: _ => .licensed
  | [false] => .pending
  | false :: true :: _ => .licensed
  | [false, false] => if lastHeld then .pending else .revoked
  | false :: false :: true :: _ => .licensed
  | false :: false :: false :: _ => .revoked

/-- At most three vistorias matter: a fourth result never changes the outcome. -/
theorem vistoria_at_most_three (lh : Bool) (r1 r2 r3 r4 : Bool) (rest : List Bool) :
    vistoriaOutcome lh (r1 :: r2 :: r3 :: r4 :: rest) = vistoriaOutcome lh [r1, r2, r3] := by
  cases r1 <;> cases r2 <;> cases r3 <;> rfl

/-! ## Article 41 — offences and coimas (half-cents) -/

inductive Offence
  | noLicence        -- n.º 1 a)
  | unsafeEquipment  -- n.º 1 b)
  | envGrave         -- n.º 2 a)–b)
  | envLeve          -- n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 5/2008 [decreto] art. 41 n.º 1 a)–b) (vigor 1900-01-01). Frames in cents: a) 20 000 € to
44 891,81 €; b) 20 000 € to 200 000 €. -/
def n1Frame : Offence → Option Frame
  | .noLicence => some ⟨2000000, 4489181⟩
  | .unsafeEquipment => some ⟨2000000, 20000000⟩
  | _ => none

/-- Source: DL 5/2008 [decreto] art. 41 n.ºs 2–3 (vigor 1900-01-01). Lei 50/2006 class: n.º 2 grave, n.º 3 leve. -/
def envClass : Offence → Option Grav
  | .envGrave => some .grave
  | .envLeve => some .leve
  | _ => none

/-- Source: DL 5/2008 [decreto] art. 41 n.ºs 1, 4 (vigor 1900-01-01). n.º 1 frame in half-cents; negligence or
attempt: "limites mínimos e máximos … reduzidos a metade". -/
def frame41n1 (o : Offence) (negligentOrAttempt : Bool) : Option Frame :=
  (n1Frame o).map fun f => if negligentOrAttempt then f else ⟨2 * f.lo, 2 * f.hi⟩

/-- Source: DL 5/2008 [decreto] art. 41 n.ºs 2–4 (vigor 1900-01-01). Environmental offences, half-cents, frame of
Lei 50/2006 for the class, person and culpa. `n4Separate = true` (main reading): n.º 4 does not halve again the
Lei 50/2006 negligence frame; `false`: it does. Attempt is left to Lei 50/2006 under the main reading (`none`). -/
def envFrame (n4Separate : Bool) (o : Offence) (w : Who) (c : Cul) (attempt : Bool) : Option Frame :=
  match envClass o with
  | none => none
  | some g =>
    let f := t15 g w c
    if n4Separate then (if attempt then none else some ⟨2 * f.lo, 2 * f.hi⟩)
    else if attempt || c == .neg then some f else some ⟨2 * f.lo, 2 * f.hi⟩

theorem envFrame_readings_differ (o : Offence) (ho : envClass o ≠ none) (w : Who) :
    envFrame true o w .neg false ≠ envFrame false o w .neg false := by
  cases o <;> simp [envClass] at ho <;> cases w <;> decide

/-- Source: DL 5/2008 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Publicity possible for a grave (n.º 2) conviction
when the concrete coima exceeds half the abstract maximum (both in the same unit). -/
def publicityPossible (o : Offence) (coima absMax : Nat) : Bool := o == .envGrave && absMax < 2 * coima

theorem n1_frames_nonempty (o : Offence) (b : Bool) (f : Frame) (h : frame41n1 o b = some f) : f.lo ≤ f.hi := by
  cases o <;> cases b <;> simp [frame41n1, n1Frame] at h <;> subst h <;> decide

/-! ## Article 43 — precautionary measures -/

/-- Source: DL 5/2008 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Measures available when the gravity justifies them
and they are adequate to avoid or reduce the harm (judgment inputs). -/
def cautelarAvailable (gravityJustifies adequate : Bool) : Bool := gravityJustifies && adequate

/-- Source: DL 5/2008 [decreto] art. 43 n.º 1 c) (vigor 1900-01-01). Caução "cujo montante corresponde ao limite
máximo da coima abstractamente aplicável" (half-cents; n.º 1 offences, main reading for n.ºs 2–3). -/
def caucao43 (o : Offence) (w : Who) (c : Cul) (attempt : Bool) : Option Nat :=
  match frame41n1 o (c == .neg || attempt) with
  | some f => some f.hi
  | none => (envFrame true o w c attempt).map (·.hi)

theorem caucao43_noLicence_neg : caucao43 .noLicence .sing .neg false = some 4489181 := rfl

/-! ## Article 44 — destination of the coimas (milli-percent) -/

inductive Beneficiary | state | managingEntity | reportingEntity | instructingEntity | decidingEntity
  deriving DecidableEq, Repr

/-- Source: DL 5/2008 [decreto] art. 44 a)–e) (vigor 1900-01-01). Shares of the n.º 1 coimas: 60 % State, 10 % each
for the managing, reporting, instructing and deciding entities. -/
def share44 : Beneficiary → Rate
  | .state => 60000
  | _ => 10000

theorem share44_total :
    share44 .state + share44 .managingEntity + share44 .reportingEntity + share44 .instructingEntity +
      share44 .decidingEntity = 100000 := by decide

/-! ## Article 47 — transitional regime -/

/-- Source: DL 5/2008 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Projects covered by n.º 1 may expand in the
pre-commercial regime "até uma potência total de 25 MW" (kW) when the grid can receive the energy. -/
def expansionAllowed (coveredByN1 : Bool) (totalKW : Nat) (gridCanReceive : Bool) : Bool :=
  coveredByN1 && totalKW ≤ 25000 && gridCanReceive

/-- Source: DL 5/2008 [decreto] art. 47 n.º 3 (vigor 1900-01-01). No prior tender for procedures begun at IPTM "até
31 de Dezembro de 2006". -/
def noTenderNeeded (beganAtIPTM : Bool) (procedureStart : Date) : Bool :=
  beganAtIPTM && decide (procedureStart ≤ ⟨2006, 12, 31⟩)

/-- Source: DL 5/2008 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Ongoing projects may move into the zone if suitable,
the promoter requests it within one year of the constitution of the managing entity, and the entity accepts. -/
def transitionAllowed (ongoing suitable accepted : Bool) (entityConstituted request : Date) : Bool :=
  ongoing && suitable && accepted && decide (request ≤ Law.Prazos.addMonths entityConstituted 12)

/-- Source: DL 5/2008 [decreto] art. 47 n.º 5 (vigor 1900-01-01). Competing projects are ranked by the seniority of
their requests for prior information (earlier first). -/
def ranksBefore (pipA pipB : Date) : Bool := decide (pipA < pipB)

/-- Source: DL 5/2008 [decreto] art. 47 n.º 6 (vigor 1900-01-01). The DPM titles lapse, without compensation, unless
adaptation is requested within six months of the acceptance. -/
def titleLapses (acceptance : Date) (adaptationRequest : Option Date) : Bool :=
  match adaptationRequest with
  | none => true
  | some r => decide (Law.Prazos.addMonths acceptance 6 < r)

/-! ## Article 48 — removal of infrastructure -/

/-- Source: DL 5/2008 [decreto] art. 48 n.º 1 (vigor 1900-01-01). On extinction of the licence of establishment the
promoter must remove all the installation, whatever the regime. -/
def removalObligation (_r : Regime) (licenceExtinct : Bool) : Bool := licenceExtinct

/-- Source: DL 5/2008 [decreto] art. 48 n.ºs 2–5 (vigor 1900-01-01). Self-help removal by the managing entity (at the
promoter's cost, with recourse to the caução) once the 90-day order is not complied with. `literal = true`: the
order of n.º 2 and hence n.ºs 3–5 cover only demonstration-of-concept installations; `false`: every regime. -/
def entityMayRemove (literal : Bool) (r : Regime) (notifDay today : Nat) (removed : Bool) : Bool :=
  (!literal || r == .demo) && !removed && decide (notifDay + 90 < today)

/-- Finding that depends on the reading: outside the demonstration of concept, the obligation to
remove has no self-help remedy if n.º 2 covers only the demonstration. If n.º 2 covers every
installation, the remedy exists and there is no defect. -/
theorem art48_selfhelp_only_demo (r : Regime) (hr : r ≠ .demo) (n t : Nat) :
    removalObligation r true = true ∧ entityMayRemove true r n t false = false ∧
      (n + 90 < t → entityMayRemove false r n t false = true) := by
  cases r <;> simp_all [removalObligation, entityMayRemove]

end Law.Acts.DL_5_2008.P007
