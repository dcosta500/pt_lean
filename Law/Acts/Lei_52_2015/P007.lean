import Law.Prazos.Auxiliares

/-!
# Lei 52/2015 (RJSPTP — public passenger transport regime), batch Lei_52_2015_007

## Articles formalized
Approving law (`[decreto]`):
* art. 3: extinction of the AMTs (n.ºs 1–7 organisational, encoded only as context); n.º 8 two-year window, counted
  from entry into force, for access to central-administration mobility and competitions.
* art. 6: n.º 1 90-day deadline for the implementing legislation (and the revocation taking effect only then);
  n.º 2 State agreements with CIM/AM/municipalities by 30 June 2016; n.º 3 survival of old regulations until
  amended, insofar as not contrary to the law.
* art. 9: end dates of RTA road concessions not awarded competitively (n.ºs 2–4: the earlier of the title's own
  term and 3 Dec 2019 / 30 June 2016).
* art. 10 (vigor 2019-11-30): provisional maintenance capped at 3 Dec 2019, except the n.º 3 extension (procedures
  submitted to the AMT before 3 Dec 2019; until conclusion, at most two years); no exclusivity unless granted.
* art. 11: 90-day information duty (from RJSPTP entry), consequences of failure, 90-day validation, no
  compensation unless PSOs are imposed.
* art. 13: compensation contracts for pre-RJSPTP services by 30 June 2016.
* art. 15: regulation within 90 days of publication.
* art. 17: entry into force 60 days after publication (2015-06-09), art. 8 on the following day.
RJSPTP (`[anexo]`):
* art. 11: financing — the municipal transport tax (base n.ºs 6–7, cap 2 % n.º 8, competent municipality /
  agreement n.ºs 3–5), State co-financing of heavy/light metro (eligible share n.º 10, conditions n.ºs 11, 13,
  exclusions n.º 12).
* art. 14: minimum service levels to be ensured, and their implementation assessed, by 3 Dec 2019.
* art. 19: direct award; emergency extension; n.º 4 cap (time needed for a tender, never above two years).
* art. 22: registration within 60 days, updates within 60 days of a modification, annual report by the end of the
  first semester of the following year.
* art. 24: PSO compensation capped by the net financial effect (n.ºs 3–4); default price elasticity −1/3 (n.º 5).
* art. 31: the six cumulative limits on punctual adjustments (10 % / 25 % of vehicle·km, zero net balance, …),
  no compensation within the limits, 30 days' notice.
* art. 44: suspension (≤ 1 year) or revocation after notice, hearing (≥ 5 working days) and
  persisting breach; suspension of compensation while the breach lasts.
* art. 45: contractual fines, once the repair period has ended without repair; 10 working days to
  pay, then the guarantee, then deduction from compensation.
* art. 46: offences and coima frames; the frames of negligence and of the attempt.
* art. 47: accessory sanctions (RGCO art. 21 n.º 1 b), g)) only for art. 46 a), d); at most two years.
* art. 48: AMT competence; the authorities' duty to transmit facts (two readings, see findings).
* art. 49: split of coima proceeds 25 % / 45 % / 30 %.

## Modelling choices and readings
* Money in cents, rates in milli-percent; coima bounds compared exactly (negligent maxima compared as `2·fine ≤
  max`, since 44 891,81 € / 2 is not a whole number of cents).
* "N dias após / a contar de" read as start day excluded. Months and years use `addMonths`.
* The calendar is `Law.Prazos.calendario`: national holidays; regional and municipal holidays are
  not in it. The last day for an act or a report in consecutive days (decreto arts. 6 n.º 1, 11
  n.º 1 and 15; anexo art. 22) passes from a Sunday or holiday (Código Civil, arts. 279 e) and
  296). The fixed dates 30 June 2016 and 3 December 2019 are working days. Entry into force,
  validities, windows and notice periods (decreto arts. 3 n.º 8, 9, 10 and 17; anexo arts. 19 and
  31 n.º 4) do not pass.
* Decreto art. 11 n.º 1: the 90 days are consecutive, as a reporting duty done «de acordo com o
  artigo 22.º do RJSPTP»; missing them bars the provisional authorisation. The other reading takes
  working days (CPA art. 87): the period would end on 14 December 2015 instead of 6 November.
* Decreto art. 11 n.º 3 and anexo art. 44 n.º 2: the validation and the hearing are acts of an
  administrative procedure, in working days (CPA art. 87 c)); art. 44 n.º 1 leaves out the breaches
  regulated by a contract. The other reading takes consecutive days.
* Anexo art. 45 n.º 1: the notice is «para reparar o incumprimento, no prazo definido no contrato»,
  so no fine is due for a breach repaired within it. The other reading takes the notice as a mere
  precondition, with a fine even then. The last day of the period is an input, as the contract sets
  it.
* Anexo art. 11 n.º 7: what is paid to subcontracted operators leaves the base of the operator who
  pays it. The other reading exempts the subcontractor on what it receives, and the main operator
  pays on all its revenue.
* Anexo art. 31: n.º 3 only excludes compensation within the limits; outside them the article says
  nothing (`none`). The 30 days of n.º 4 are consecutive (Código dos Contratos Públicos, art. 471
  n.º 1 b), through anexo art. 53), and a notice period does not pass.
* Anexo art. 46 n.º 5 sets no reduced frame of its own. The one for negligence comes from RGCO art.
  17 n.ºs 3–4, and the one for the attempt from arts. 13 n.º 2 and 18 n.º 3, through n.º 4.
* The RJSPTP is the annex of the law, so its entry into force is taken to be the law's (art. 17), 2015-08-08.
* Decreto art. 9: the "data limite do período referido na alínea d) do n.º 3 do artigo 8.º do Regulamento" is an EU
  date not in the DB: it is a parameter. Titles outside n.ºs 2–4 (e.g. renewed after the limit for a period other
  than five years and not provisionally, or awarded after the limit but past the initial 10 years) fall only under
  n.º 1 (Regulation art. 8 n.º 3, not in the DB): `concessionEnd` returns `none` for them. Note, not a finding.
* Decreto art. 10 n.º 3: the text does not say from when the two years run; the start is a parameter `extStart`.
* Anexo art. 22 n.º 2: "no prazo de 60 dias ... ou após o início da exploração de qualquer novo serviço" read as
  60 days from the start of the new service.
* Anexo art. 24 n.º 3: the net financial effect is (costs with PSO − costs without) − (revenue with − revenue
  without); a negative effect gives a zero cap.
* Anexo art. 46: frames for b) and h) are not set by the article; RGCO art. 17 (DL 433/1982, read from the DB) is
  the fallback through n.º 4. RGCO art. 17 sets no minimum for legal persons: modelled as 0.
* Judgments ("interesse público relevante", "grave ou reiterado", "prazo razoável", "não contrarie") are `Bool`
  inputs.

## Notes (not findings)
* Anexo art. 46 n.º 1 d) punishes subcontracting without authorisation «em violação do disposto no
  n.º 3 do artigo 17.º e no n.º 1 do artigo 32.º». The authorisation for internal operators is in
  art. 17 n.º 2; n.º 3 is on the assignment of their position. Read literally, this only matters for
  an internal operator running a service without a contract, since the others fall under art. 32
  n.º 1, and art. 3 f) lets a contract be «um ou vários atos juridicamente vinculativos».
* Anexo art. 46 n.º 3: for c), f), g) a natural person faces a minimum (15 000 €) above the maximum for a), d), e)
  (3 740 €): a legislative choice, shown by `cfg_singular_min_above_ade_max`.
* Anexo art. 49: if the AMT itself detects the facts there is no "entidade que transmite"; the 25 % share then has no
  recipient. Harmless gap in the text, not modelled.

## Findings
* Anexo art. 46 sets no frame for n.º 1 b) and h): n.º 1 makes b) (breach of PSOs) and h) (operating
  without the provisional authorisation) offences «punível com coima», but n.ºs 2 and 3 set frames
  only for a), d), e) and c), f), g) (`bh_no_special_frame`). The two offences still have a coima:
  n.º 4 sends to the RGCO, whose art. 17 gives the general limits (3,74 € to 3 740,98 € for natural
  persons; up to 44 891,81 €, with no minimum stated, for legal persons).
  `h_coletiva_frame_wider_than_a` only compares h) with a), which is another offence (operating
  without «contrato ou autorização», arts. 15 and 16).
* Anexo art. 48 n.º 3 has the authorities transmit to the AMT «os factos subsumíveis aos tipos
  contraordenacionais previstos no artigo anterior». The previous article, 47, is about accessory
  sanctions; the types are in art. 46, and art. 49 a) uses the same words with the right number
  («previstos no artigo 46.º»). Only the wrong reference is claimed. That the authorities need not
  transmit the facts of b), c) and e) to h), which art. 47 does not mention, is the literal result
  of it (`transmit_readings_differ`), which nobody would defend.

## Left out
Decreto art. 3 n.ºs 1–7 and anexo art. 48 n.ºs 1–2 are organisational (succession, transfer of
staff/assets, AMT competence); only the decidable parts are encoded. Also left out: the notice to
the AMT of the acts that extend a provisional regime (decreto art. 10 n.º 4) and the sharing of the
benefit that an obligation brings to other operators (anexo art. 24 n.º 6).
-/

namespace Law.Acts.Lei_52_2015.P007

open Law Law.Prazos

/-! ## Helpers -/

/-- The earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-! ## Decreto art. 17 / art. 15 — entry into force and regulation -/

/-- Publication date of Lei 52/2015 (DR n.º 111/2015, Série I, 2015-06-09), as shown in the DB header. -/
def publication : Date := ⟨2015, 6, 9⟩

/-- Source: Lei 52/2015 [decreto] art. 17 (vigor 1900-01-01). The law enters into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: Lei 52/2015 [decreto] art. 17 (vigor 1900-01-01). Exception: art. 8 enters into force the day after publication. -/
def art8EntryIntoForce : Date := publication.addDays 1

/-- RJSPTP (annex) entry into force: the annex is part of the law, so it follows art. 17. -/
def rjsptpEntry : Date := entryIntoForce

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 8, 8⟩ := by decide +kernel
theorem art8EntryIntoForce_eq : art8EntryIntoForce = ⟨2015, 6, 10⟩ := by decide +kernel

/-- Source: Lei 52/2015 [decreto] art. 15 (vigor 1900-01-01). Deadline for the regulation: 90 days
from publication, passed from a Sunday or holiday. -/
def regulationDeadline : Date := fimDoPrazo publication 90

theorem regulationDeadline_eq : regulationDeadline = ⟨2015, 9, 7⟩ := by decide +kernel

/-- The regulation deadline (art. 15) falls after entry into force (art. 17): the law starts to apply before its
regulation is due. -/
theorem regulation_due_after_entry : entryIntoForce < regulationDeadline := by decide +kernel

/-! ## Decreto art. 3 n.º 8 — workers' mobility window -/

/-- Source: Lei 52/2015 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Former AMT workers may use central-administration
internal mobility and competitions for two years counted from entry into force. -/
def workerMobilityOpen (formerAmtWorker : Bool) (d : Date) : Bool :=
  formerAmtWorker && decide (entryIntoForce ≤ d) && decide (d ≤ addMonths entryIntoForce 24)

theorem workerMobility_last_day : workerMobilityOpen true ⟨2017, 8, 8⟩ = true := by decide +kernel
theorem workerMobility_closed_after : workerMobilityOpen true ⟨2017, 8, 9⟩ = false := by decide +kernel

/-! ## Decreto art. 6 -/

/-- Source: Lei 52/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The implementing legislation
must be adopted within 90 days of entry into force; an end on a Sunday or holiday passes. -/
def implementingLegislationDeadline : Date := fimDoPrazo entryIntoForce 90

/-- Source: Lei 52/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The revocation of the regimes in art. 16 b), c), e)
takes effect only when the specific legislation on that matter enters into force (`none` while it has not). -/
def revocationEffective (specificLegislationInForce : Option Date) (d : Date) : Bool :=
  match specificLegislationInForce with
  | none => false
  | some e => decide (e ≤ d)

/-- Source: Lei 52/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Deadline for the State's interadministrative
delegation agreements. -/
def stateDelegationDeadline : Date := ⟨2016, 6, 30⟩

/-- Source: Lei 52/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Counterparty: municipality for municipal services,
otherwise an intermunicipal community or metropolitan area. -/
inductive Counterparty | municipality | cimOrAm deriving DecidableEq, Repr

def delegationCounterpartyOk (municipalService : Bool) (c : Counterparty) : Bool :=
  if municipalService then c == .municipality || c == .cimOrAm else c == .cimOrAm

/-- Source: Lei 52/2015 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Regulations on tickets/discounts, express and school
transport in force at entry into force remain until amended, in what does not contradict the law. -/
def oldRegulationApplies (inForceAtEntry amended contradictsLaw : Bool) : Bool :=
  inForceAtEntry && !amended && !contradictsLaw

/-! ## Decreto art. 9 — end of non-competitive RTA road concessions -/

/-- Source: Lei 52/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Final cap for n.ºs 2–3. -/
def cap2019 : Date := ⟨2019, 12, 3⟩
/-- Source: Lei 52/2015 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Final cap for n.º 4. -/
def cap2016 : Date := ⟨2016, 6, 30⟩

/-- How an RTA road title came about. -/
inductive TitleEvent
  /-- awarded or renewed before the Regulation's limit date (n.º 2) -/
  | beforeLimit
  /-- awarded after the limit date; `inInitial10y` = still in the initial 10-year period at RJSPTP entry (n.º 3) -/
  | awardedAfter (inInitial10y : Bool)
  /-- renewed after the limit date; `fiveYearsOrProvisional` = for an extra five years or provisionally (n.º 4) -/
  | renewedAfter (fiveYearsOrProvisional : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 52/2015 [decreto] art. 9 n.ºs 2–4 (vigor 1900-01-01). End of an RTA road title not awarded
competitively: the earlier of its own term and the cap; `none` when only n.º 1 (Regulation art. 8 n.º 3) applies. -/
def concessionEnd (ev : TitleEvent) (ownTerm : Date) : Option Date :=
  match ev with
  | .beforeLimit => some (dmin ownTerm cap2019)
  | .awardedAfter true => some (dmin ownTerm cap2019)
  | .renewedAfter true => some (dmin ownTerm cap2016)
  | _ => none

theorem dmin_le_right (a b : Date) : dmin a b ≤ b := by
  unfold dmin; split
  · assumption
  · exact Nat.le_refl _

theorem concessionEnd_le_cap (ev : TitleEvent) (t e : Date) (h : concessionEnd ev t = some e) :
    e ≤ cap2019 := by
  have h16 : cap2016 ≤ cap2019 := by decide +kernel
  cases ev with
  | beforeLimit => simp only [concessionEnd, Option.some.injEq] at h; subst h; exact dmin_le_right _ _
  | awardedAfter b =>
    cases b <;> simp only [concessionEnd, Option.some.injEq, reduceCtorEq] at h
    subst h; exact dmin_le_right _ _
  | renewedAfter b =>
    cases b <;> simp only [concessionEnd, Option.some.injEq, reduceCtorEq] at h
    subst h; exact Nat.le_trans (dmin_le_right t cap2016) h16

/-! ## Decreto art. 10 — provisional maintenance -/

/-- Source: Lei 52/2015 [decreto] art. 10 n.ºs 1, 3 (vigor 2019-11-30). Whether a provisional authorisation (or its
extension) may run until `endDate`. Without the n.º 3 conditions the cap is 3 Dec 2019; with them (procedures
submitted to the AMT before 3 Dec 2019) the extension lasts until the procedures end and at most two years from
`extStart` (start not fixed by the text). `relevantPublicInterest` is the n.º 1 justification. -/
def provisionalEndAllowed (relevantPublicInterest : Bool) (amtSubmission : Option Date)
    (procedureEnd extStart endDate : Date) : Bool :=
  relevantPublicInterest &&
  (decide (endDate ≤ cap2019) ||
    match amtSubmission with
    | some s => decide (s < cap2019) && decide (endDate ≤ procedureEnd) &&
                decide (endDate ≤ addMonths extStart 24)
    | none => false)

/-- Source: Lei 52/2015 [decreto] art. 10 n.º 2 (vigor 2019-11-30). Provisional operation confers exclusivity only if
the authority expressly provides it. -/
def provisionalExclusive (expresslyGranted : Bool) : Bool := expresslyGranted

/-- Without a timely AMT submission, nothing runs past 3 Dec 2019. -/
theorem provisional_no_submission (pi : Bool) (pe xs e : Date)
    (h : provisionalEndAllowed pi none pe xs e = true) : e ≤ cap2019 := by
  simp [provisionalEndAllowed] at h; exact h.2

/-! ## Decreto art. 11 — information requirement -/

/-- Source: Lei 52/2015 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Last day for operators to
provide updated information: 90 consecutive days from the entry into force of the RJSPTP. -/
def infoDeadline : Date := fimDoPrazo rjsptpEntry 90

/-- Source: Lei 52/2015 [decreto] art. 11 n.ºs 1–2 (vigor 1900-01-01). The authorisation presupposes effective
operation and timely information; late or missing information bars the request. -/
def mayRequestProvisional (effectiveOperation : Bool) (infoProvided : Option Date) : Bool :=
  effectiveOperation &&
  match infoProvided with
  | some p => decide (p ≤ infoDeadline)
  | none => false

/-- Source: Lei 52/2015 [decreto] art. 11 n.º 2 a) (vigor 1900-01-01). On day `today`, the service
may be cancelled: the last day has passed and the information was not provided by it. -/
def mayCancelService (today : Date) (infoProvided : Option Date) : Bool :=
  emFalta infoDeadline today infoProvided

/-- Nothing is missing up to 6 November 2015. In working days it would end on 14 December. -/
example : [(9, 1), (11, 6), (11, 7)].map (fun (m, d) => mayCancelService ⟨2015, m, d⟩ none) =
      [false, false, true] ∧
    fimDiasUteis rjsptpEntry 90 = ⟨2015, 12, 14⟩ := by
  decide +kernel

/-- Source: Lei 52/2015 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Last day for the authority to
validate: 90 working days after the information is provided. -/
def validationDeadline (provided : Date) : Date := fimDiasUteis provided 90

/-- Provided on 6 November 2015, it may be validated until 16 March 2016. -/
example : validationDeadline ⟨2015, 11, 6⟩ = ⟨2016, 3, 16⟩ := by decide +kernel

/-- Source: Lei 52/2015 [decreto] art. 11 n.º 4 (vigor 1900-01-01). No compensation unless PSOs are imposed (then per
the RJSPTP). -/
def provisionalCompensable (psoImposed : Bool) : Bool := psoImposed

theorem infoDeadline_eq : infoDeadline = ⟨2015, 11, 6⟩ := by decide +kernel

/-! ## Decreto art. 13 -/

/-- Source: Lei 52/2015 [decreto] art. 13 (vigor 1900-01-01). PSO compensation for services awarded before the RJSPTP
must be formalised by contract by 30 June 2016. -/
def psoContractDeadline : Date := ⟨2016, 6, 30⟩

def psoContractOnTime (awardedBeforeRjsptp : Bool) (contractDate : Option Date) : Bool :=
  !awardedBeforeRjsptp ||
  match contractDate with
  | some c => decide (c ≤ psoContractDeadline)
  | none => false

/-! ## Anexo art. 11 — financing -/

/-- Source: Lei 52/2015 [anexo] art. 11 n.º 8 (vigor 1900-01-01). Ceiling of the transport tax percentage: 2 %. -/
def taxRateCap : Rate := 2000

/-- Source: Lei 52/2015 [anexo] art. 11 n.ºs 6–7 (vigor 1900-01-01). Tax base: tariff revenue and social-tariff
compensations, net of VAT, earned in the authority's area as own revenue, minus amounts paid to subcontracted
operators. -/
def taxBase (tariffNetVat socialCompNetVat paidToSubcontractors : Cents) : Cents :=
  tariffNetVat + socialCompNetVat - paidToSubcontractors

/-- Source: Lei 52/2015 [anexo] art. 11 n.ºs 6, 8 (vigor 1900-01-01). Tax due (10⁻⁵ cent), `none` if the approved
rate exceeds 2 %. -/
def transportTax (rate : Rate) (tariffNetVat socialCompNetVat paidToSubcontractors : Cents) : Option Int :=
  if 0 ≤ rate ∧ rate ≤ taxRateCap then
    some (scaled (taxBase tariffNetVat socialCompNetVat paidToSubcontractors) rate)
  else none

/-- Source: Lei 52/2015 [anexo] art. 11 n.ºs 3–5 (vigor 1900-01-01). Who receives the tax: the municipality for municipal
services; for intermunicipal/inter-regional services the CIM/AM, and only if the member municipalities agreed. -/
inductive TaxRecipient | municipality | cimOrAm | none_ deriving DecidableEq, Repr

def taxRecipient (municipalService municipalAgreement : Bool) : TaxRecipient :=
  if municipalService then .municipality else if municipalAgreement then .cimOrAm else .none_

/-- Source: Lei 52/2015 [anexo] art. 11 n.º 10 (vigor 1900-01-01). The State may co-finance only the part of the
investment not covered by operating results, EU funds or other sources. -/
def cofinanceableShare (investment opResults euFunds other : Cents) : Cents :=
  max 0 (investment - opResults - euFunds - other)

/-- Inputs of n.ºs 11 and 13. -/
structure CofinConditions where
  authorityCofinances : Bool      -- n.º 11 a)
  municipalFeesExempt : Bool      -- n.º 11 b)
  stateBudgetAvailable : Bool     -- n.º 11 c)
  fitsStatePolicy : Bool          -- n.º 11 d)
  costBenefitShown : Bool         -- n.º 13 a)
  financialViabilityShown : Bool  -- n.º 13 b)
  demandFitShown : Bool           -- n.º 13 c)
  sizingOptimised : Bool          -- n.º 13 d)
  betterThanRoadAndLightRail : Bool -- n.º 13 e)

/-- Source: Lei 52/2015 [anexo] art. 11 n.ºs 9, 11, 13 (vigor 1900-01-01). State co-financing of metro investment
requires all conditions; n.º 13 e) only for heavy metro. -/
def stateCofinancingAllowed (heavyMetro : Bool) (c : CofinConditions) : Bool :=
  c.authorityCofinances && c.municipalFeesExempt && c.stateBudgetAvailable && c.fitsStatePolicy &&
  c.costBenefitShown && c.financialViabilityShown && c.demandFitShown && c.sizingOptimised &&
  (!heavyMetro || c.betterThanRoadAndLightRail)

/-- Source: Lei 52/2015 [anexo] art. 11 n.º 12 (vigor 1900-01-01). Excluded items: operation/maintenance/renewal, and
works not directly related to long-life transport infrastructure. -/
inductive CostItem | longLifeInfra | rollingStock | equipment | operationMaintenanceRenewal | urbanOrRoadWorks
  deriving DecidableEq, Repr

def cofinanceableItem : CostItem → Bool
  | .operationMaintenanceRenewal | .urbanOrRoadWorks => false
  | _ => true

theorem cofinanceableShare_le (i r e o : Cents) (hr : 0 ≤ r) (he : 0 ≤ e) (ho : 0 ≤ o) (hi : 0 ≤ i) :
    0 ≤ cofinanceableShare i r e o ∧ cofinanceableShare i r e o ≤ i := by
  unfold cofinanceableShare Cents at *; rw [Int.max_def]; split <;> omega

/-! ## Anexo art. 14 — minimum service levels -/

/-- Source: Lei 52/2015 [anexo] art. 14 n.ºs 1, 3 (vigor 1900-01-01). Date by which minimum levels must be ensured and
their implementation assessed. -/
def minLevelsDeadline : Date := ⟨2019, 12, 3⟩

def minLevelsOnTime (achieved : Option Date) : Bool :=
  match achieved with
  | some a => decide (a ≤ minLevelsDeadline)
  | none => false

/-! ## Anexo art. 19 — direct award -/

/-- Source: Lei 52/2015 [anexo] art. 19 n.ºs 2–4 (vigor 1900-01-01). Exceptional direct award or emergency extension
(the latter by agreement with the operator, only in emergency): the period may not exceed the time needed for a tender
nor two years (24 months). -/
def exceptionalContractOk (exceptionalCase emergency extension operatorAgrees : Bool)
    (months monthsNeededForTender : Nat) : Bool :=
  (if extension then emergency && operatorAgrees else exceptionalCase || emergency) &&
  decide (months ≤ monthsNeededForTender) && decide (months ≤ 24)

theorem exceptional_le_two_years (a b c d : Bool) (m n : Nat) (h : exceptionalContractOk a b c d m n = true) :
    m ≤ 24 := by
  simp [exceptionalContractOk] at h; omega

/-! ## Anexo art. 22 — information duty -/

/-- Source: Lei 52/2015 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Last day to register: 60 days
from the RJSPTP entry for services already operating, or from the start of a new service; an end
on a Sunday or holiday passes. -/
def registrationDeadline (newServiceStart : Option Date) : Date :=
  fimDoPrazo (newServiceStart.getD rjsptpEntry) 60

/-- Source: Lei 52/2015 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Last day to update: 60 days from
the entry into force of a modification, passed from a Sunday or holiday. -/
def updateDeadline (modification : Date) : Date := fimDoPrazo modification 60

/-- Source: Lei 52/2015 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Annual report and accounts for
year `y` by the end of the first semester of `y + 1`, passed from a Sunday or holiday. -/
def annualReportDeadline (y : Nat) : Date := passaFim ⟨y + 1, 6, 30⟩

/-- 19 July 2026 and 30 June 2024 are Sundays. -/
example : registrationDeadline (some ⟨2026, 5, 20⟩) = ⟨2026, 7, 20⟩ ∧
    updateDeadline ⟨2026, 5, 20⟩ = ⟨2026, 7, 20⟩ ∧
    annualReportDeadline 2023 = ⟨2024, 7, 1⟩ := by
  decide +kernel

theorem registrationDeadline_existing : registrationDeadline none = ⟨2015, 10, 7⟩ := by decide +kernel

/-! ## Anexo art. 24 — PSO compensation -/

/-- Source: Lei 52/2015 [anexo] art. 24 n.ºs 3–4 (vigor 1900-01-01). Net financial effect of the PSO: cost increase
minus revenue increase, PSO scenario vs. market scenario. -/
def netFinancialEffect (costWith costWithout revWith revWithout : Cents) : Cents :=
  (costWith - costWithout) - (revWith - revWithout)

/-- Source: Lei 52/2015 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Compensation may not exceed the net financial
effect (zero if the effect is not positive). -/
def compensationAllowed (comp costWith costWithout revWith revWithout : Cents) : Bool :=
  decide (0 ≤ comp) && decide (comp ≤ max 0 (netFinancialEffect costWith costWithout revWith revWithout))

/-- Source: Lei 52/2015 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Price elasticity of demand as a fraction
(num, den): the contract or act value if any, otherwise −1/3. -/
def elasticity (contractValue : Option (Int × Nat)) : Int × Nat := contractValue.getD (-1, 3)

/-- Predicted demand change (milli-percent, scaled by the denominator) for a price change `dp` (milli-percent):
`den · Δq = num · Δp`. -/
def demandChangeOk (contractValue : Option (Int × Nat)) (dp dq : Int) : Bool :=
  let e := elasticity contractValue
  decide ((e.2 : Int) * dq = e.1 * dp)

/-- Default: a 3 % tariff cut raises demand by 1 %. -/
example : demandChangeOk none (-3000) 1000 = true := by decide +kernel

/-! ## Anexo art. 31 — punctual adjustments -/

/-- Inputs for an adjustment. -/
structure Adjustment where
  contractYear : Nat           -- 1-based year of contract
  affectedVkm : Nat            -- vehicle·km affected by the modification in that year
  contractVkm : Nat            -- annual vehicle·km in the contract
  newVkm : Nat                 -- annual vehicle·km after the adjustment
  changesDailyStartEnd : Bool  -- c)
  addsOperatingDays : Bool     -- d)
  increasesFleetOrStaff : Bool -- e)
  changesRemuneration : Bool   -- f)

/-- Source: Lei 52/2015 [anexo] art. 31 n.º 2 (vigor 1900-01-01). The six cumulative conditions: at most 10 % of
annual vehicle·km affected (25 % in the first two contract years), equal net balance, no earlier start/later end,
no added days, no added fleet/staff, no change in remuneration. -/
def adjustmentWithinLimits (a : Adjustment) : Bool :=
  let pct := if a.contractYear ≤ 2 then 25 else 10
  decide (100 * a.affectedVkm ≤ pct * a.contractVkm) && a.newVkm == a.contractVkm &&
  !a.changesDailyStartEnd && !a.addsOperatingDays && !a.increasesFleetOrStaff && !a.changesRemuneration

/-- Source: Lei 52/2015 [anexo] art. 31 n.ºs 1, 4 (vigor 1900-01-01). A reasoned public-interest
adjustment within the limits, notified at least 30 consecutive days ahead, is valid. -/
def adjustmentValid (reasonedPublicInterest : Bool) (a : Adjustment) (noticeDays : Nat) : Bool :=
  reasonedPublicInterest && adjustmentWithinLimits a && decide (30 ≤ noticeDays)

/-- Source: Lei 52/2015 [anexo] art. 31 n.º 3 (vigor 1900-01-01). No compensation within the limits;
`none` outside them, on which the article says nothing. -/
def adjustmentCompensable (a : Adjustment) : Option Bool :=
  if adjustmentWithinLimits a then some false else none

/-- 20 % of the vehicle·km: excluded in the second year, not settled by art. 31 in the third. -/
example : [2, 3].map (fun y =>
      adjustmentCompensable ⟨y, 20, 100, 100, false, false, false, false⟩) =
    [some false, none] := by
  decide +kernel

/-- The 25 % allowance is a cliff at the end of the second year. -/
theorem adjustment_cliff_year3 :
    adjustmentWithinLimits ⟨2, 20, 100, 100, false, false, false, false⟩ = true ∧
    adjustmentWithinLimits ⟨3, 20, 100, 100, false, false, false, false⟩ = false := by decide +kernel

/-! ## Anexo art. 44 — non-compliance -/

/-- The two sanctions of art. 44 n.º 1. -/
inductive Sanction44 | suspension (months : Nat) | revocation deriving DecidableEq, Repr

/-- Source: Lei 52/2015 [anexo] art. 44 n.ºs 1–4 (vigor 1900-01-01). Suspension (≤ 12 months) or
revocation: serious or repeated breach not regulated by a contract, a hearing period from
`notified` to `hearingEnd` of at least 5 working days, and a breach that persists. -/
def sanction44Allowed (seriousOrRepeated regulatedByContract : Bool) (notified hearingEnd : Date)
    (breachPersists : Bool) (s : Sanction44) : Bool :=
  seriousOrRepeated && !regulatedByContract && decide (fimDiasUteis notified 5 ≤ hearingEnd) &&
  breachPersists &&
  match s with
  | .suspension m => decide (m ≤ 12)
  | .revocation => true

/-- Notified on Monday 2 March 2026, the hearing period runs at least to the 9th, not the 7th. -/
example : [7, 9].map (fun d =>
      sanction44Allowed true false ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ true .revocation) =
    [false, true] := by
  decide +kernel

/-- Source: Lei 52/2015 [anexo] art. 44 n.º 5 (vigor 1900-01-01). Compensation payments may be suspended while a serious
or repeated breach lasts. -/
def compensationMaySuspend (seriousOrRepeated breachOngoing : Bool) : Bool := seriousOrRepeated && breachOngoing

/-! ## Anexo art. 45 — contractual fines -/

/-- Source: Lei 52/2015 [anexo] art. 45 n.º 5 (vigor 1900-01-01). Voluntary payment period: 10
working days from notification. -/
def finePaymentDeadline (notified : Date) : Date := fimDiasUteis notified 10

/-- How an unpaid fine is recovered. -/
inductive Recovery | none_ | guarantee | guaranteeThenDeduction | deduction deriving DecidableEq, Repr

/-- Source: Lei 52/2015 [anexo] art. 45 n.ºs 5–6 (vigor 1900-01-01). After the period without payment: the guarantee if
it exists; if none or insufficient, deduction from PSO compensation owed. -/
def fineRecovery (paidInTime : Bool) (guarantee fine : Cents) : Recovery :=
  if paidInTime then .none_
  else if guarantee ≤ 0 then .deduction
  else if guarantee < fine then .guaranteeThenDeduction
  else .guarantee

/-- Source: Lei 52/2015 [anexo] art. 45 n.ºs 1, 7 (vigor 1900-01-01). On day `today`, a fine needs
the prior notice to repair, the repair period ended on `repairEnd` without repair, and an amount
between the contractual minimum and maximum. -/
def contractualFineOk (priorNotice : Bool) (repairEnd today : Date) (repaired : Option Date)
    (minF maxF fine : Cents) : Bool :=
  priorNotice && emFalta repairEnd today repaired && decide (minF ≤ fine) && decide (fine ≤ maxF)

/-- Period ending on 10 April 2026: no fine on that day, one on the 11th unless repaired by then. -/
example : [10, 11].map (fun d =>
      contractualFineOk true ⟨2026, 4, 10⟩ ⟨2026, 4, d⟩ none 100 500 200) = [false, true] ∧
    contractualFineOk true ⟨2026, 4, 10⟩ ⟨2026, 4, 30⟩ (some ⟨2026, 4, 10⟩) 100 500 200 =
      false := by
  decide +kernel

/-- Notified on 4 March 2024, due on the 18th. From 27 April 2026, 1 May is not a working day. -/
example : finePaymentDeadline ⟨2024, 3, 4⟩ = ⟨2024, 3, 18⟩ ∧
    finePaymentDeadline ⟨2026, 4, 27⟩ = ⟨2026, 5, 12⟩ := by
  decide +kernel

/-! ## Anexo arts. 46–49 — offences -/

/-- Source: Lei 52/2015 [anexo] art. 46 n.º 1 (vigor 1900-01-01). The eight offences a)–h). -/
inductive Offence | a | b | c | d | e | f | g | h deriving DecidableEq, Repr

inductive Agent | singular | coletiva deriving DecidableEq, Repr

/-- Source: Lei 52/2015 [anexo] art. 46 n.ºs 2–3 (vigor 1900-01-01). Special coima frames (cents): a), d), e) 1 250–3 740 €
(natural) or 10 000–30 000 € (legal); c), f), g) 15 000–44 891,81 €; none set for b), h). -/
def specialFrame : Offence → Agent → Option (Cents × Cents)
  | .a, .singular | .d, .singular | .e, .singular => some (125000, 374000)
  | .a, .coletiva | .d, .coletiva | .e, .coletiva => some (1000000, 3000000)
  | .c, _ | .f, _ | .g, _ => some (1500000, 4489181)
  | .b, _ | .h, _ => none

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–2 (vigor 2002-01-01). RGCO default frame: natural persons
3,74–3 740,98 €; legal persons maximum 44 891,81 € (no minimum stated: 0). -/
def rgcoDefault : Agent → Cents × Cents
  | .singular => (374, 374098)
  | .coletiva => (0, 4489181)

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 3–4 (vigor 2002-01-01). Negligence: default maxima 1 870,49 € / 22 445,91 €;
where the law does not distinguish, half the maximum. Returns (min, 2·max) to keep halves exact. -/
def rgcoNegligentDefault : Agent → Cents × Cents
  | .singular => (374, 2 * 187049)
  | .coletiva => (0, 2 * 2244591)

/-- The form of the offence (art. 46 n.º 5): there is no negligent attempt. -/
inductive Forma | dolo | negligencia | tentativa deriving DecidableEq, Repr

/-- The frame of an attempt: half the minimum `lo` to half the maximum `hi` of the consummated
offence, compared exactly.
Source: DL 433/1982 [corpo] art. 13 n.º 2 (vigor 1995-10-01).
Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). -/
def atenuacaoEspecial (lo hi fine : Cents) : Bool :=
  decide (lo ≤ 2 * fine) && decide (2 * fine ≤ hi)

/-- Source: Lei 52/2015 [anexo] art. 46 n.ºs 2–5 (vigor 1900-01-01). Whether `fine` lies in the
frame of the offence in that form; negligence has half the maximum (RGCO art. 17 n.ºs 3–4, via
n.º 4); b), h) fall back to the RGCO. -/
def fineAdmissible (o : Offence) (ag : Agent) (forma : Forma) (fine : Cents) : Bool :=
  let (lo, hi) := (specialFrame o ag).getD (rgcoDefault ag)
  let (loN, hiN2) := (specialFrame o ag).getD (rgcoNegligentDefault ag)
  match forma with
  | .dolo => decide (lo ≤ fine) && decide (fine ≤ hi)
  | .negligencia => decide (loN ≤ fine) && decide (2 * fine ≤ hiN2)
  | .tentativa => atenuacaoEspecial lo hi fine

/-- An attempt of a) by a natural person goes from 625 € to 1 870 €. -/
example : [62499, 62500, 100000, 187000, 187001].map (fineAdmissible .a .singular .tentativa) =
      [false, true, true, true, false] ∧
    [Forma.dolo, .negligencia].map (fineAdmissible .a .singular · 100000) = [false, false] := by
  decide +kernel

/-- Finding: art. 46 sets no frame for offences b) and h); the RGCO supplies it through n.º 4. -/
theorem bh_no_special_frame (ag : Agent) : specialFrame .b ag = none ∧ specialFrame .h ag = none := by
  cases ag <;> decide

/-- A comparison, not a finding. For a legal person the RGCO frame of h) has no stated minimum
(modelled as 0) and goes up to 44 891,81 €; the frame of a), another offence, goes from 10 000 € to
30 000 €. -/
theorem h_coletiva_frame_wider_than_a :
    fineAdmissible .h .coletiva .dolo 100 = true ∧
    fineAdmissible .a .coletiva .dolo 100 = false ∧
    fineAdmissible .h .coletiva .dolo 4489181 = true ∧
    fineAdmissible .a .coletiva .dolo 4489181 = false := by
  decide

/-- Every frame, in any of the three forms, is non-empty. -/
theorem frames_nonempty (o : Offence) (ag : Agent) (forma : Forma) :
    ∃ x, fineAdmissible o ag forma x = true := by
  cases o <;> cases ag <;> cases forma <;>
    first
    | exact ⟨1500000, by decide⟩
    | exact ⟨1000000, by decide⟩
    | exact ⟨125000, by decide⟩
    | exact ⟨374, by decide⟩

/-- Note: a natural person committing c), f), g) faces a minimum above the maximum for a), d), e). -/
theorem cfg_singular_min_above_ade_max :
    ∀ x, fineAdmissible .c .singular .dolo x = true →
      fineAdmissible .a .singular .dolo x = false := by
  intro x h
  simp [fineAdmissible, specialFrame] at h ⊢
  unfold Cents at *
  omega

/-- Source: Lei 52/2015 [anexo] art. 47 (vigor 1900-01-01). Accessory sanctions (RGCO art. 21 n.º 1 b) interdiction,
g) suspension of authorisations) only for offences a) and d), for at most two years (24 months). -/
inductive Accessory | interdiction | suspension deriving DecidableEq, Repr

def accessoryAllowed (o : Offence) (_s : Accessory) (months : Nat) : Bool :=
  (o == .a || o == .d) && decide (months ≤ 24)

/-- Source: Lei 52/2015 [anexo] art. 48 n.º 3 (vigor 1900-01-01). Offences whose facts the authorities must transmit
to the AMT, literal reading: the types "previstos no artigo anterior" (art. 47, which names only a), d)). -/
def mustTransmitLiteral (o : Offence) : Bool := o == .a || o == .d

/-- Source: Lei 52/2015 [anexo] art. 48 n.º 3 (vigor 1900-01-01). Intended reading: all art. 46 types (as in art. 49 a)). -/
def mustTransmitIntended (_o : Offence) : Bool := true

/-- Finding: art. 48 n.º 3 says «artigo anterior» (47) where it means art. 46. The reference as
printed and the corrected one differ exactly on b), c), e), f), g), h). Only the wrong reference is
claimed, not that those facts need not be transmitted. -/
theorem transmit_readings_differ (o : Offence) :
    mustTransmitLiteral o ≠ mustTransmitIntended o ↔ (o ≠ .a ∧ o ≠ .d) := by
  cases o <;> decide

/-- Source: Lei 52/2015 [anexo] art. 49 (vigor 1900-01-01). Split of coima proceeds (milli-percent): 25 % to the
transmitting entity, 45 % to the AMT, 30 % to the State. -/
def shareTransmitter : Rate := 25000
def shareAMT : Rate := 45000
def shareState : Rate := 30000

/-- The three shares exhaust the proceeds exactly, for any amount. -/
theorem shares_exhaust (x : Cents) :
    scaled x shareTransmitter + scaled x shareAMT + scaled x shareState = scaled x 100000 := by
  unfold scaled shareTransmitter shareAMT shareState; omega

end Law.Acts.Lei_52_2015.P007
