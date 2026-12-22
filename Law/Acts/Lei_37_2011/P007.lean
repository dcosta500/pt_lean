import Law.Common

/-!
# Lei 37/2011 (transmissão e circulação de produtos relacionados com a defesa), arts. 7–14, 16, 17, 19, 24, 26,
# 29, 33–35, 37, 39–41

## Articles formalized
* 7 (general licences: who may use them, the six-element structure, 30-day prior notification of first use).
* 8 (global licences: 3-year validity from issue, renewable successively for equal periods on request).
* 9 (semester reporting within 5 working days; non-use reported with the same periodicity).
* 10 (individual licences: cases a)–d), export validity 6 months – 1 year, documents for the request).
* 11 (transit licences: request ≥ 30 days before arrival, documents, risk class for munitions, storage,
  60-day non-extendable stay from issue, loss to the State).
* 12 (A.T.A. carnet: return within 1 year, CII / individual licence requirement, scope).
* 13 (grounds for amendment/suspension/revocation, expiry of global/individual licences and certificates, lapse
  of the transit licence after 60 days without entry).
* 14 (CII: when required, 6-month validity, CGE request within 30 days of customs validation).
* 16 (certification: six cumulative requirements, CCED contents, validity ≤ 5 years).
* 17 (verification at least every 3 years; measures on failure; communication to Commission/Member States).
* 19 (MNE opinion: when required, binding, 30 days, silence = favourable).
* 24 (record keeping: ≥ 10 years from the end of the calendar year of the operation).
* 26 (decision on requests within 45 days of receipt).
* 29 (customs: suspension ≤ 30 working days on grounds a)/b), for products received under a transfer licence and
  incorporated).
* 33, 34 (criminal frames), 35 (accessory penalties), 37 (legal persons: fine conversion 1 month = 10 days,
  25 €–5000 € per day, mandatory dissolution), 39 (coimas, doubling, halving, recidivism), 40 (accessory
  sanctions), 41 (competence, 60 % / 40 % split).

## Modelling choices and readings
* Calendar-day deadlines are day indices (`Nat`); year/month validities use `Date` with `addMonths` (day of the
  month kept, end-of-month clamping not decided by the statute and not treated). Working days (arts. 9, 29) are
  working-day indices.
* Durations of prison are in months (1 year = 12 months), which is what art. 37 n.º 3 converts.
* Money in cents. Recidivism raises the minimum by one third: kept exact by scaling all coima limits by 3
  (`recidLo3`).
* Judgment facts (security interests, "medidas adequadas", "associação criminosa", founders' intent, reiterated
  use) are `Bool` inputs.
* Art. 39 n.º 7: "não podendo estas ser inferiores ao valor da coima aplicada pela infracção anterior, desde que o
  limite mínimo desta não seja superior ao daquela" is read with "desta" = the previous infringement, "daquela" =
  the present one. Recidivism (n.º 8) requires dolo in both infringements, so it never combines with the
  negligence halving (n.º 4).
* Art. 37 n.º 2–3 for the negligent crime of art. 34 n.º 4 (fine only, no prison frame): the legal-person frame is
  taken to be the natural-person fine frame itself (no conversion possible); not otherwise encoded.

## Findings
* `art35a_states_no_maximum`: art. 35 a) sets the ban on requesting licences and certificates «por
  um período de tempo não inferior a dois anos» and states no maximum, while the sanctions of
  art. 40 a) and b) have one («até dois anos», «até cinco anos»). It does not follow that the ban
  has no limit: art. 42 n.º 1 applies «subsidiariamente, o Código Penal, o Regime Jurídico das Armas
  e suas Munições e o Regime Geral das Contra-Ordenações», and the first two set maxima for their
  bans: Lei 5/2006 art. 90 n.º 2 («o máximo igual ao limite superior da moldura penal do crime em
  causa») and art. 92 n.º 2 («máxima de 10 anos»), and art. 66 n.º 1 of the Código Penal
  (DL 48/1995, «por um período de 2 a 8 anos»). Art. 42 does not say which of them applies.

## Notes (not findings)
* Art. 11 n.º 2 lets the transit request be filed as late as 30 days before arrival, while art. 26 gives 45 days to
  decide: a request filed on the last admissible day may lawfully be decided 15 days after the goods arrive
  (`transit_timely_request_decided_after_arrival`). The filing rule is a latest date; earlier filing avoids it.
* Arts. 11 n.º 7 and 13 n.º 3 both run 60 days from the issue of the transit licence: goods entering late have
  only the remainder of the 60 days to stay (`transit_stay_left`); entry on day 60 leaves no stay.
* Art. 37 n.º 3 applied to the prison maxima of arts. 33 (5 y), 34 n.º 1 (10 y) and 34 n.º 3 (12 y) gives
  600 / 1200 / 1440 days, exactly the natural-person fine maxima of the same articles (`lp_conversion_matches`).
* Art. 38 n.º 1 a) («omissão de informação às autoridades competentes»), c) and h) («não comunicação das
  informações ... dentro dos prazos») can all describe a late art. 9 report, with frames of art. 39 n.º 1 vs n.º 2
  (max 100 000 € vs 25 000 €, `art9_overlap_frames_differ`); ordinarily resolved by specialty (h)).
* Art. 39 n.º 7 floor never exceeds the present maximum (`recid_floor_le_max`), and the raised minimum stays below
  the maximum (`recidLo_le_hi`).
* Art. 35 a) gives no start point for the 2-year minimum when the conviction is a fine (only "termo do cumprimento
  da pena de prisão" or, if suspended, "trânsito em julgado"): encoded as `none`.

## Left out
Arts. 7 n.º 4, 14 n.º 5, 17 n.ºs 3–5, 19 n.º 4, 24 n.º 1, 29 n.ºs 2, 4, 5, 37 n.º 7 and 41 n.ºs 1–2 are
competences or information duties with nothing to decide, encoded at most as the actor.
-/

namespace Law.Acts.Lei_37_2011.P007

open Law

/-- Same day, `k` months later (end-of-month clamping not treated). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Same day and month, `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-! ## Art. 7: general licences -/

/-- Source: Lei 37/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The six mandatory elements of a general licence. -/
structure GeneralLicenceText where
  objecto : Bool
  descricao : Bool
  produtos : Bool
  condicoes : Bool
  restricoesExportacao : Bool
  revogacaoSuspensao : Bool

/-- Source: Lei 37/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). A general licence follows the structure iff all six elements are present. -/
def GeneralLicenceText.wellFormed (g : GeneralLicenceText) : Bool :=
  g.objecto && g.descricao && g.produtos && g.condicoes && g.restricoesExportacao && g.revogacaoSuspensao

/-- Source: Lei 37/2011 [decreto] art. 7 n.ºs 1, 3 (vigor 1900-01-01). A supplier may use a general licence on day
`use` iff established in Portugal, it respects the licence conditions, and (for the first use) it notified the
DGAIED or the competent authority of the Member State of dispatch at least 30 days before. -/
def mayUseGeneralLicence (establishedPT conditionsMet firstUse : Bool) (notifiedDay : Option Nat) (use : Nat) : Bool :=
  establishedPT && conditionsMet &&
    (!firstUse || match notifiedDay with
      | some n => n + 30 ≤ use
      | none => false)

/-! ## Art. 8: global licences -/

/-- Source: Lei 37/2011 [decreto] art. 8 n.º 3 (vigor 1900-01-01). End of validity after `renewals` successive
3-year renewals requested by the operator: 3 years from issue for each period. -/
def globalExpiry (issue : Date) (renewals : Nat) : Date := addYears issue (3 * (renewals + 1))

/-- Source: Lei 37/2011 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A global licence covers an operation iff it is
within validity and the product and recipient are among those specified; no quantity or value limit. -/
def globalCovers (issue : Date) (renewals : Nat) (op : Date) (productListed recipientListed : Bool) : Bool :=
  decide (issue ≤ op) && decide (op < globalExpiry issue renewals) && productListed && recipientListed

/-! ## Art. 9: mandatory reporting -/

/-- Source: Lei 37/2011 [decreto] art. 9 n.ºs 1, 2 (vigor 1900-01-01). The semester report (of transactions, or of
non-use) is timely iff made within the 5 working days after the end of the semester; `wd` = index of the working
day after semester end on which it is made (1 = first working day). -/
def semesterReportTimely (wd : Nat) : Bool := 1 ≤ wd && wd ≤ 5

/-- Source: Lei 37/2011 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Last day of the semester containing month `m`. -/
def semesterEnd (y m : Nat) : Date := if m ≤ 6 then ⟨y, 6, 30⟩ else ⟨y, 12, 31⟩

/-! ## Art. 10: individual licences -/

/-- Source: Lei 37/2011 [decreto] art. 10 n.º 1 (vigor 1900-01-01). An individual licence is the instrument when any
of a) single operation, b) security / public order, c) international obligations, d) supplier does not meet the
global-licence conditions. -/
def individualLicenceCase (singleOp securityOrPublicOrder intlObligations notGlobalEligible : Bool) : Bool :=
  singleOp || securityOrPublicOrder || intlObligations || notGlobalEligible

/-- Source: Lei 37/2011 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Admissible validity of an individual export
licence: from 6 months to 1 year from issue. -/
def individualValidityOk (issue expiry : Date) : Bool :=
  decide (addMonths issue 6 ≤ expiry) && decide (expiry ≤ addYears issue 1)

/-- Source: Lei 37/2011 [decreto] art. 10 n.º 3 (vigor 1900-01-01). An export request is complete iff accompanied by
the end-user certificate and the international import certificate (or equivalent). -/
def individualExportRequestComplete (endUserCert importCertOrEquiv : Bool) : Bool :=
  endUserCert && importCertOrEquiv

/-! ## Art. 11: transit -/

/-- Source: Lei 37/2011 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The transit request (day `req`) is timely iff
filed at least 30 days before arrival. -/
def transitRequestTimely (req arrival : Nat) : Bool := req + 30 ≤ arrival

/-- Source: Lei 37/2011 [decreto] art. 11 n.ºs 3–5 (vigor 1900-01-01). Request complete: copy of the export licence
and of the import certificate (or equivalent); the end-user certificate / translations when required; the risk class
for munitions and explosives. -/
def transitRequestComplete (exportLicence importCert : Bool) (endUserRequired endUser : Bool)
    (translationRequired translated : Bool) (munitions riskClassGiven : Bool) : Bool :=
  exportLicence && importCert && (!endUserRequired || endUser) && (!translationRequired || translated) &&
    (!munitions || riskClassGiven)

/-- Source: Lei 37/2011 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Products in transit are lost to the State iff
still in national territory more than 60 days (non-extendable) after the licence issue. -/
def transitLost (issue day : Nat) (stillInPT : Bool) : Bool := stillInPT && issue + 60 < day

/-- Source: Lei 37/2011 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The transit licence lapses if the products have
not entered national territory within 60 days of issue. -/
def transitLapsed (issue : Nat) (entry : Option Nat) (today : Nat) : Bool :=
  match entry with
  | some e => issue + 60 < e
  | none => issue + 60 < today

/-- Source: Lei 37/2011 [decreto] art. 26 (vigor 1900-01-01). Last day for deciding a request for a licence or
certificate: 45 days after receipt. -/
def decisionDeadline (receipt : Nat) : Nat := receipt + 45

theorem transit_timely_request_decided_after_arrival (arrival : Nat) (h : 30 ≤ arrival) :
    transitRequestTimely (arrival - 30) arrival = true ∧ arrival < decisionDeadline (arrival - 30) := by
  unfold transitRequestTimely decisionDeadline; simp; omega

/-- Days of lawful stay left to goods entering on day `e` (arts. 11 n.º 7 / 13 n.º 3, both from issue). -/
theorem transit_stay_left (issue e : Nat) (hie : issue ≤ e) (h : transitLapsed issue (some e) 0 = false) (d : Nat)
    (hd : transitLost issue (e + d) true = false) : d ≤ 60 - (e - issue) := by
  simp [transitLapsed, transitLost] at *; omega

/-! ## Art. 12: A.T.A. carnet -/

/-- Source: Lei 37/2011 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Goods the carnet covers. -/
inductive AtaGoods | amostras | equipamentoDemonstracao | feiraExposicao | outro
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 12 n.ºs 1–3 (vigor 1900-01-01). A temporary operation under an A.T.A.
carnet is compliant iff the goods are in scope, the CII (temporary import) or individual licence (temporary
export) exists, and the goods returned to the State of origin within one year. -/
def ataCompliant (g : AtaGoods) (isImport hasCII hasIndividual : Bool) (start : Date) (returned : Option Date) : Bool :=
  decide (g ≠ .outro) && (if isImport then hasCII else hasIndividual) &&
    match returned with
    | some r => decide (r ≤ addYears start 1)
    | none => false

/-! ## Art. 13: amendment, suspension, revocation, expiry -/

/-- Licence types. -/
inductive Licence | geral | global | individual | transito
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Grounds to amend, suspend or revoke a licence at
any time: a) security/public order/public security or breach of conditions; b) false/incomplete information for
using a general licence; c) issue of a global/individual/transit licence obtained by false declarations; d) decisive
data not communicated; e) a prerequisite ceased. -/
def revocable (l : Licence) (security breach falseInfoForUse falseDeclForIssue decisiveOmitted prerequisiteCeased : Bool) :
    Bool :=
  security || breach ||
    (falseInfoForUse && l == .geral) || (falseDeclForIssue && l != .geral) || decisiveOmitted || prerequisiteCeased

/-- Source: Lei 37/2011 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Global and individual licences and certificates
expire when their validity ends. -/
def expired (expiry today : Date) : Bool := decide (expiry ≤ today)

/-! ## Art. 14: CII and CGE -/

/-- Source: Lei 37/2011 [decreto] art. 14 n.º 1 (vigor 1900-01-01). An import needs a CII unless it is the
reimport of products temporarily exported under a general licence. -/
def ciiRequired (reimportUnderGeneral : Bool) : Bool := !reimportUnderGeneral

/-- Source: Lei 37/2011 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The CII is valid for six months from issue. -/
def ciiExpiry (issue : Date) : Date := addMonths issue 6

/-- Source: Lei 37/2011 [decreto] art. 14 n.º 4 (vigor 1900-01-01). The CGE request is timely iff made within 30
days after the customs validation. -/
def cgeRequestTimely (validation req : Nat) : Bool := validation ≤ req && req ≤ validation + 30

/-! ## Arts. 16–17: certification -/

/-- Source: Lei 37/2011 [decreto] art. 16 n.ºs 1, 2 (vigor 1900-01-01). Certification requires all six
requirements; f) requires the compliance programme description to contain all seven items of n.º 2. -/
def certifiable (experience industrial responsible commitmentD commitmentE : Bool)
    (programmeItems : List Bool) : Bool :=
  experience && industrial && responsible && commitmentD && commitmentE &&
    programmeItems.length == 7 && programmeItems.all id

/-- Source: Lei 37/2011 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The CCED validity may not exceed five years
from issue. -/
def ccedValidityOk (issue expiry : Date) : Bool := decide (expiry ≤ addYears issue 5)

/-- Source: Lei 37/2011 [decreto] art. 17 n.ºs 1, 2 (vigor 1900-01-01). Verification is due at least every three
years (gap between successive verifications ≤ 3 years); on failure the DGAIED takes measures. -/
def verificationOnTime (last next : Date) : Bool := decide (next ≤ addYears last 3)

/-! ## Art. 19: opinion of the MNE -/

/-- Operations of art. 19. -/
inductive Op | exportacao | reexportacao | exportacaoTemporaria | importacaoTemporaria | transito
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 19 n.ºs 1–3 (vigor 1900-01-01). Whether the MNE opinion is required:
exports, re-exports and transit always; temporary exports for demonstrations/tests/exhibitions; temporary
imports for maintenance/repair of third-country property. -/
def mneOpinionRequired : Op → (demoOrFair maintenanceThirdCountry : Bool) → Bool
  | .exportacao, _, _ => true
  | .reexportacao, _, _ => true
  | .transito, _, _ => true
  | .exportacaoTemporaria, d, _ => d
  | .importacaoTemporaria, _, m => m

/-- Source: Lei 37/2011 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Binding opinion due within 30 days; absent on
time, it is favourable. `issued = some (day, favourable)`. -/
def mneOpinionFavourable (request : Nat) (issued : Option (Nat × Bool)) : Bool :=
  match issued with
  | some (d, fav) => if d ≤ request + 30 then fav else true
  | none => true

/-! ## Art. 24: records -/

/-- Source: Lei 37/2011 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Records must be kept for at least 10 years
from the end of the calendar year of the operation: until 31 December of year + 10. -/
def recordsKeepUntil (opYear : Nat) : Date := ⟨opYear + 10, 12, 31⟩

/-- Source: Lei 37/2011 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Records may be discarded on `d` only after that. -/
def mayDiscardRecords (opYear : Nat) (d : Date) : Bool := decide (recordsKeepUntil opYear < d)

/-! ## Art. 29: customs suspension -/

/-- Source: Lei 37/2011 [decreto] art. 29 n.º 3 (vigor 1900-01-01). DGAIED may suspend the export for `wd` working
days iff the products were received from another Member State under a transfer licence and incorporated, a) relevant
information was not considered or b) circumstances changed, and `wd ≤ 30`. -/
def suspensionLawful (receivedUnderTransfer incorporated infoIgnored circumstancesChanged : Bool) (wd : Nat) : Bool :=
  receivedUnderTransfer && incorporated && (infoIgnored || circumstancesChanged) && wd ≤ 30

/-! ## Arts. 33, 34, 37: criminal frames (prison in months, fine in days) -/

/-- A criminal frame: prison maximum (and minimum) in months, or alternative fine maximum in days. -/
structure CrimeFrame where
  prisonMinMonths : Option Nat
  prisonMaxMonths : Option Nat
  fineMaxDays : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 33 (vigor 1900-01-01). False declarations: prison up to 5 years or fine up to
600 days. -/
def frame33 : CrimeFrame := ⟨none, some 60, 600⟩

/-- Source: Lei 37/2011 [decreto] art. 34 n.ºs 1–4 (vigor 1900-01-01). Smuggling (and unlicensed technical
assistance, n.º 2): 2–10 years or fine up to 1200 days; criminal association: 4–12 years or up to 1440 days;
negligence: fine up to 360 days. Subsidiary "se ao facto não couber pena mais grave". -/
def frame34 (association negligent : Bool) : CrimeFrame :=
  if negligent then ⟨none, none, 360⟩
  else if association then ⟨some 48, some 144, 1440⟩
  else ⟨some 24, some 120, 1200⟩

/-- Source: Lei 37/2011 [decreto] art. 37 n.ºs 2, 3 (vigor 1900-01-01). Legal-person fine days: each month of the
natural-person prison frame is 10 days of fine. -/
def lpFineDays (prisonMonths : Nat) : Nat := 10 * prisonMonths

/-- Source: Lei 37/2011 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Daily amount between 25 € and 5000 €. -/
def lpDailyOk (daily : Cents) : Bool := 2500 ≤ daily && daily ≤ 500000

theorem lp_conversion_matches :
    lpFineDays 60 = frame33.fineMaxDays ∧
    lpFineDays 120 = (frame34 false false).fineMaxDays ∧
    lpFineDays 144 = (frame34 true false).fineMaxDays := by decide

/-- Highest legal-person fine under these articles: 1440 days × 5000 € = 7 200 000 €. -/
theorem lp_fine_max (days : Nat) (daily : Cents) (hd : days ≤ lpFineDays 144) (h : lpDailyOk daily = true) :
    (days : Int) * daily ≤ 720000000 := by
  simp only [lpDailyOk, lpFineDays, Bool.and_eq_true, decide_eq_true_eq] at h hd
  unfold Cents at *
  have : (days : Int) ≤ 1440 := by omega
  have h0 : (0 : Int) ≤ days := by omega
  calc (days : Int) * daily ≤ 1440 * daily := Int.mul_le_mul_of_nonneg_right this (by omega)
    _ ≤ 1440 * 500000 := by omega
    _ = 720000000 := by decide

/-- Source: Lei 37/2011 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Dissolution is mandatory for criminal
association, founders' exclusive/predominant criminal intent, or reiterated use of the entity for these crimes. -/
def dissolutionMandatory (association foundersIntent reiteratedUse : Bool) : Bool :=
  association || foundersIntent || reiteratedUse

/-- Source: Lei 37/2011 [decreto] art. 37 n.º 5 (vigor 1900-01-01). For an entity without legal personality, the
fine is paid from the common assets and, if absent or insufficient, jointly by each associate: the associates' share
is the shortfall. -/
def associatesShortfall (fine commonAssets : Cents) : Cents := max 0 (fine - commonAssets)

/-! ## Art. 35: accessory ban -/

/-- Kind of principal penalty. -/
inductive Sentence
  | prison (endOfServing : Date)
  | suspended (finalJudgment : Date)
  | fine
  deriving Repr

/-- Source: Lei 37/2011 [decreto] art. 35 a) (vigor 1900-01-01). Anchor of the minimum period: end of serving the
prison term or, if suspended, the date the conviction became final; the text gives none for a fine. -/
def ban35Anchor : Sentence → Option Date
  | .prison e => some e
  | .suspended f => some f
  | .fine => none

/-- Source: Lei 37/2011 [decreto] art. 35 a) (vigor 1900-01-01). A ban ending on `banEnd` is admissible iff it runs
at least two years after the anchor (no maximum stated). -/
def ban35Ok (s : Sentence) (banEnd : Date) : Bool :=
  match ban35Anchor s with
  | some a => decide (addYears a 2 ≤ banEnd)
  | none => false

/-- **Finding.** Art. 35 a), taken alone, states no maximum: for every year `N`, a ban that ends
after `N` meets it. The subsidiary law of art. 42 n.º 1, which has maxima, is not modelled. -/
theorem art35a_states_no_maximum (a : Date) (N : Nat) :
    ∃ e : Date, ban35Ok (.prison a) e = true ∧ N < e.y := by
  refine ⟨⟨(addYears a 2).y + N + 1, (addYears a 2).m, a.d⟩, ?_, by simp only; omega⟩
  simp only [ban35Ok, ban35Anchor, decide_eq_true_eq]
  show Date.key _ ≤ Date.key _
  simp only [Date.key, addYears, addMonths]
  have h1 : (a.m - 1 + 12 * 2) % 12 + 1 ≤ 12 := by omega
  omega

/-- Source: Lei 37/2011 [decreto] art. 35 b) (vigor 1900-01-01). Means of transport, products and equipment used are
lost to the State unless they belong to a person to whom no responsibility can be attributed. -/
def forfeit35 (ownerNotResponsible : Bool) : Bool := !ownerNotResponsible

/-! ## Art. 39: coimas -/

/-- Class of contra-ordenação by alínea of art. 38 n.º 1. -/
inductive Alinea | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Which alíneas carry the heavier frame (as
grouped by art. 39 n.ºs 1–2). -/
def heavy : Alinea → Bool
  | .a | .b | .c | .d | .f => true
  | .e | .g | .h => false

/-- Source: Lei 37/2011 [decreto] art. 39 n.ºs 1–4 (vigor 1900-01-01). Coima frame (cents): 1000 €–100 000 € for
alíneas a), b), c), d), f); 250 €–25 000 € for e), g), h); both limits doubled for legal persons; halved for
negligence. -/
def coimaFrame (x : Alinea) (legalPerson negligent : Bool) : Cents × Cents :=
  let base : Cents × Cents := if heavy x then (100000, 10000000) else (25000, 2500000)
  let lp : Cents × Cents := if legalPerson then (2 * base.1, 2 * base.2) else base
  if negligent then (lp.1 / 2, lp.2 / 2) else lp

theorem coimaFrame_nonempty (x : Alinea) (lp ng : Bool) : (coimaFrame x lp ng).1 < (coimaFrame x lp ng).2 := by
  cases x <;> cases lp <;> cases ng <;> decide

/-- Source: Lei 37/2011 [decreto] art. 39 n.ºs 7, 8 (vigor 1900-01-01). Recidivist (both infringements with dolo,
second within the prescription period of the first): scaled-by-3 minimum = max(4/3 · minimum, previous coima,
the latter only if the previous minimum is not above the present one). -/
def recidLo3 (x : Alinea) (legalPerson : Bool) (prevX : Alinea) (prevApplied : Cents) : Cents :=
  let lo := (coimaFrame x legalPerson false).1
  let raised := 4 * lo
  if (coimaFrame prevX legalPerson false).1 ≤ lo then max raised (3 * prevApplied) else raised

/-- Source: Lei 37/2011 [decreto] art. 39 n.º 8 (vigor 1900-01-01). Recidivism condition. -/
def recidivist (prevDolo curDolo : Bool) (prevConviction curFact prevPrescriptionEnd : Nat) : Bool :=
  prevDolo && curDolo && prevConviction ≤ curFact && curFact ≤ prevPrescriptionEnd

theorem recidLo_le_hi (x : Alinea) (lp : Bool) : 4 * (coimaFrame x lp false).1 ≤ 3 * (coimaFrame x lp false).2 := by
  cases x <;> cases lp <;> decide

/-- The art. 39 n.º 7 floor never pushes the minimum above the present maximum (same agent, both dolo). -/
theorem recid_floor_le_max (x px : Alinea) (lp : Bool) (prev : Cents)
    (hprev : prev ≤ (coimaFrame px lp false).2) :
    recidLo3 x lp px prev ≤ 3 * (coimaFrame x lp false).2 := by
  unfold recidLo3
  unfold Cents at *
  cases x <;> cases px <;> cases lp <;> simp [coimaFrame, heavy, Int.max_le] at * <;> omega

/-- A late art. 9 report fits alínea a)/c) and h): the maxima differ by a factor of 4. -/
theorem art9_overlap_frames_differ (lp ng : Bool) :
    (coimaFrame .a lp ng).2 = 4 * (coimaFrame .h lp ng).2 := by
  cases lp <;> cases ng <;> decide

/-- Source: Lei 37/2011 [decreto] art. 39 n.º 5 (vigor 1900-01-01). Who answers jointly for a legal person's coima. -/
inductive JointlyLiable | orgaoMaximo | socio | mandatario | administrador | gerente
  deriving DecidableEq, Repr

/-! ## Art. 40: accessory sanctions -/

/-- Accessory sanctions of art. 40 (durations in months). -/
inductive Accessory
  | suspensaoLicencas (months : Nat)
  | semLicencaGeral (months : Nat)
  | semNovaGlobal (months : Nat)

/-- Source: Lei 37/2011 [decreto] art. 40 (vigor 1900-01-01). Admissible accessory sanctions: a) suspension of
licences up to 2 years; b) no use of general licences up to 5 years; c) no new global licence for 2 years, only for
breach of art. 9 n.ºs 1, 2. -/
def accessoryOk (breachArt9 : Bool) : Accessory → Bool
  | .suspensaoLicencas m => m ≤ 24
  | .semLicencaGeral m => m ≤ 60
  | .semNovaGlobal m => breachArt9 && m == 24

/-! ## Art. 41: competence and proceeds -/

/-- Source: Lei 37/2011 [decreto] art. 41 n.ºs 1, 2 (vigor 1900-01-01). Instruction by the DGAIED, decision by the
member of Government for defence. -/
inductive Stage | instrucao | decisao
  deriving DecidableEq, Repr

/-- Source: Lei 37/2011 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Proceeds (scaled by 100): 60 % to the State,
40 % to the instructing entity. -/
def proceeds100 (coima : Cents) : Cents × Cents := (60 * coima, 40 * coima)

theorem proceeds_exhaustive (c : Cents) : (proceeds100 c).1 + (proceeds100 c).2 = 100 * c := by
  unfold Cents at *; simp only [proceeds100]; omega

end Law.Acts.Lei_37_2011.P007
