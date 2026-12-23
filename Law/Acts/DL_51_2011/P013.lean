import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 51/2011 (Regulamento Geral dos Estabelecimentos Prisionais) — batch 013: decreto art. 4; anexo arts. 3, 13,
14, 21, 22, 25, 28, 31, 32, 33, 39, 47, 48, 63, 96, 108, 116, 128, 129, 149, 155, 159, 169

## Articles formalized (every article of the batch; nothing triaged)
* decreto art. 4: entry into force 60 days after publication (2011-04-11, DB header) = 2011-06-10.
* anexo art. 3: the admission decision (title + identity check, voluntary self-presentation confirmed by the court,
  refusal of someone declaring to have committed a crime) and the list of admission steps a) to i).
* anexo art. 13: the 72-hour urgency test and the routing of urgent needs (services, or the director when closed).
* anexo art. 14: individual file, cards and current account within two working days of admission.
* anexo art. 21: precarious vs definitive transfer; precarious transfers a)–c) become definitive after more than
  three months without interruption.
* anexo art. 22: who may initiate; the director's 15-day forwarding period; prior hearing unless security reasons;
  renewal of a refused request only after six months unless the grounds changed.
* anexo art. 25: presentation to the three services within 72 hours of the transfer; crediting the account.
* anexo art. 28: medication on transfer (at least eight days; eight days of substitution programme; n.ºs 1–2 not for
  hospital transfers).
* anexo art. 31: release only when no other deprivation of liberty is pending; medication up to eight days; transport
  to the island of residence paid by the DGRSP.
* anexo arts. 32, 33: return of belongings; the 60-day collection period followed by notice to the TEP; the call to
  the secretariat when the guia is silent.
* anexo art. 39: abandonment one year after release / unlawful absence / escape; sale by the end of January of the
  following year.
* anexo art. 47: where meals are taken; menus posted at least one week ahead.
* anexo art. 48: weekly food parcel of at most 1 kg, birthday cake up to 2 kg, no beverages.
* anexo art. 63: 24-hour notice of hospitalisation / serious illness; immediate notice of death to six recipients.
* anexo art. 96: access to organised sport; exclusion at 25 % unjustified absences per month.
* anexo art. 108: visitor accreditation; the provisional guide valid 30 days.
* anexo art. 116: what visitors may hand in, freely or with the director's authorisation; the 60-day seizure period.
* anexo art. 128: registered mail charged to the personal fund; refusal without balance; receipts by the end of the
  2nd working day.
* anexo art. 129: refused mail: return at the prisoner's expense, six-month deposit, official mail; who pays.
* anexo art. 149: the three regular counts; records kept for at least one year; turn changes; night checks.
* anexo art. 155: video-surveillance retention (30 days / six months / until judicial order) and access.
* anexo art. 159: handcuffs: clinical services contacted after one hour.
* anexo art. 169: consultation of the disciplinary file; redaction; preparatory documents.

## Modelling choices and readings
* Periods: art. 257 says «Os prazos previstos no presente Regulamento Geral contam-se de acordo com
  as normas previstas no Código do Procedimento Administrativo quando se trate de prazos relativos a
  procedimentos da administração penitenciária, contando-se em dias corridos nos demais casos».
  Under the CPA (art. 72 of the Code of 1991, now art. 87 of that of 2015) the day of the event is
  not counted, the period is suspended on Saturdays, Sundays and holidays, and an end on a day when
  the service is closed passes to the next working day.
* Read as periods of a procedure, in days counted under the CPA: the 15 days of art. 22 n.º 3 and
  the 30 of art. 108 n.º 3 (accreditation: the card is issued «no mesmo prazo» of the guide). The
  six months of art. 22 n.º 5 also belong to a procedure and are not «mais de seis meses» (CPA 87
  d)), but the CPA does not say how to suspend a period of months; `addMonths` gives the earliest
  end.
* Read as «demais casos», in consecutive days or hours: the 60 days to collect objects (arts. 32, 33
  and 116), the 72 hours of art. 25, the 24 of art. 63, the retention of art. 155, and the lengths
  of time of arts. 13, 21, 28, 31, 39, 47, 129, 149 and 169. The 60 days could also be read as part
  of a procedure, since the notice to the TEP follows them; they would then end later.
* The 72 hours of art. 25 n.º 2 and the 24 of art. 63 n.º 1 are not «relativos a procedimentos»: no
  decision is prepared, taken or reviewed in them. In the first the prisoner is seen by the services
  after a transfer already made; in the second the family is told of an illness. The 24 hours of
  arts. 182, 194 and 220 (`P014`) are different: they send a decision to the court or to the
  Ministério Público, for homologation or review.
* The 60 days of decreto art. 4 are outside the Regulamento Geral and run by the calendar.
* Hour/day periods with a stated trigger are `Nat` offsets from the trigger (hours or days). Working-day periods
  (art. 14, art. 128 n.º 3) take the number of working days elapsed as input (the calendar of holidays is outside
  the text). Month/year periods use `Law.Civil.GeralObrigacoes.addMonths` (CC art. 279 c)).
* "Por mais de três meses" (art. 21 n.º 3): strictly after start + 3 months. "Decorridos seis meses" (art. 22 n.º 5)
  and "decorrido um ano" (art. 39 n.º 1): on or after the anniversary.
* Judgments ("fundadas razões de ordem e segurança", "imprescindível", "comprovadamente não possa transportar",
  "se possível", "não exista inconveniente", "caso se justifique") are `Bool` inputs.
* art. 96 n.º 5 "ausência não justificada a 25 % das sessões mensais": read as at least 25 % (`≥`); the strict
  reading differs only at exactly 25 % (`sport_exclusion_readings_differ`).
* art. 128 n.º 2 "não disponha de saldo": read literally (zero balance) the expedition is refused only at zero, so a
  positive balance below the cost is not a ground of refusal; the "insufficient balance" reading differs
  (`mail_balance_readings_differ`). Kept as a note: n.º 1 makes the charge payable from the fund either way.
* art. 28 n.º 1 ("no mínimo, oito dias") vs art. 31 n.º 6 ("até oito dias"): eight days is a floor on transfer and a
  ceiling on release; the only common amount is eight (`transfer_release_meds_meet_only_at_eight`). Different
  situations, so a note, not a finding.
* art. 28 n.º 5 excludes only n.ºs 1 and 2 for hospital transfers; the n.º 4 substitution-programme doses still go
  (`hospital_substitution_still_eight`).

## Findings
* `abandon_vs_collection_window`: depends on the reading. By art. 32 n.º 2 and art. 33 n.º 5 the
  belongings a released prisoner leaves in deposit must be collected in 60 days, «findo o qual é
  efectuada comunicação ao Tribunal de Execução das Penas» for the purposes of Código art. 138
  n.º 4 i) (declaring objects lost). By art. 39 n.º 1 the objects left behind are abandoned
  «decorrido um ano sobre a data da libertação, da ausência ilegítima ou da evasão do recluso»,
  and n.º 2 has them seized and communicated to the TEP for the same purpose. If art. 39 also
  covers the objects deposited under arts. 32 and 33, the same objects have two periods: from the
  61st day to the last day before the anniversary the TEP has already been notified and they are
  not yet abandoned. If arts. 32 n.º 2 and 33 n.º 5 are the special rule for objects in deposit,
  with notice to the prisoner, and art. 39 the general one for what is left without it, as in an
  escape or unlawful absence, there is no conflict. No rule says which. The days are consecutive
  here; if the 60 were counted under the CPA (art. 257) the overlap would only start later.

## Notes (not findings)
* art. 39 n.º 2 cites "alínea i) do n.º 2 do artigo 138.º do Código"; Lei 115/2009 art. 138 n.º 2 (read from the DB,
  vigor 2023-08-20) has no alíneas, and the power to declare seized objects lost is n.º 4 i), which arts. 32 and 33
  cite. A drafting slip whose target is evident; it changes no rule.
* art. 31 has vigor 2026-03-17 in the DB (n.º 8, island transport, is the visible addition).

## Left out
The purely descriptive duties with no condition (contents of the information, inventories signed
by two officers, technical measures of art. 155 n.º 6), which are recorded as fields only where
they gate a decision.
-/

namespace Law.Acts.DL_51_2011.P013
open Law

/-! ## decreto art. 4 — entry into force -/

/-- Publication date of DL 51/2011 (DR n.º 71/2011, Série I de 2011-04-11, DB header). -/
def publication : Date := ⟨2011, 4, 11⟩

/-- Source: DL 51/2011 [decreto] art. 4 (vigor 1900-01-01). Enters into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_value : entryIntoForce = ⟨2011, 6, 10⟩ := by decide +kernel

/-! ## art. 3 — initial admission -/

inductive Presentation
  | withTitle            -- brought in under a title (warrant, order)
  | voluntarySentence    -- presents himself declaring a prison sentence to serve (n.º 2)
  | declaresCrime        -- presents himself declaring to have committed a crime (n.º 4)
  deriving DecidableEq, Repr

structure AdmissionCase where
  kind : Presentation
  titleVerified : Bool
  identityVerified : Bool
  /-- n.º 2: immediate confirmation of the grounds with the competent court. -/
  courtConfirmed : Bool

/-- Source: DL 51/2011 [anexo] art. 3 n.ºs 1–4 (vigor 1900-01-01). Admission is always preceded by checking the
title and identity; a voluntary self-presentation is admitted only after court confirmation (else refused); a person
declaring to have committed a crime is never admitted (the criminal police is called instead). -/
def admitted (c : AdmissionCase) : Bool :=
  match c.kind with
  | .withTitle => c.titleVerified && c.identityVerified
  | .voluntarySentence => c.courtConfirmed && c.titleVerified && c.identityVerified
  | .declaresCrime => false

/-- Source: DL 51/2011 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Whether the criminal police must be contacted. -/
def callPolice (c : AdmissionCase) : Bool := c.kind == .declaresCrime

theorem declares_crime_never_admitted (c : AdmissionCase) (h : c.kind = .declaresCrime) :
    admitted c = false := by simp [admitted, h]

theorem admitted_requires_identity (c : AdmissionCase) (h : admitted c = true) :
    c.identityVerified = true := by
  cases c with
  | mk k t i co => cases k <;> simp_all [admitted]

inductive AdmissionStep
  | registo | revista | inventario | telefonemas | informacoes | saude | ferimentos | higiene | apoio
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 3 n.º 5 a)–i) (vigor 1900-01-01). Steps of the admission procedure; health care
(f) only "quando necessário". -/
def admissionSteps (healthNeeded : Bool) : List AdmissionStep :=
  [.registo, .revista, .inventario, .telefonemas, .informacoes] ++
  (if healthNeeded then [.saude] else []) ++ [.ferimentos, .higiene, .apoio]

/-! ## art. 13 — urgent personal matters -/

/-- Source: DL 51/2011 [anexo] art. 13 n.º 1 (vigor 1900-01-01). A matter is urgent when it cannot wait 72 hours. -/
def urgencyHours : Nat := 72

def isUrgent (hoursItCanWait : Nat) : Bool := decide (hoursItCanWait < urgencyHours)

inductive SupportRoute | none | sentenceServices | director
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 13 n.ºs 2–3 (vigor 1900-01-01). An urgent need goes at once to the services
following the sentence or, if they are not working, to the director. -/
def supportRoute (needsSupport : Bool) (hoursItCanWait : Nat) (servicesOpen : Bool) : SupportRoute :=
  if needsSupport && isUrgent hoursItCanWait then
    if servicesOpen then .sentenceServices else .director
  else .none

/-! ## art. 14 — file, cards and account -/

/-- Source: DL 51/2011 [anexo] art. 14 n.ºs 1–2 (vigor 1900-01-01). The individual file, the identification and user
cards and the current account are due within two working days of admission. Input: working days elapsed since
admission when each was done. -/
def fileWorkingDays : Nat := 2

def art14OK (fileDone cardsDone accountDone : Nat) : Prop :=
  fileDone ≤ fileWorkingDays ∧ cardsDone ≤ fileWorkingDays ∧ accountDone ≤ fileWorkingDays

/-! ## art. 21 — precarious and definitive transfer -/

inductive PrecariousReason
  | actoProcessual | hospital | formacao | visitas | disciplinar | meioEspecial
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Only reasons a) to c) can convert. -/
def convertible : PrecariousReason → Bool
  | .actoProcessual | .hospital | .formacao => true
  | _ => false

/-- Source: DL 51/2011 [anexo] art. 21 n.ºs 2–3 (vigor 1900-01-01). A precarious transfer for reasons a)–c) becomes
definitive when it lasts without interruption for more than three months (strictly after start + 3 months). -/
def becomesDefinitive (r : PrecariousReason) (start asOf : Date) (uninterrupted : Bool) : Bool :=
  convertible r && uninterrupted && decide (Law.Civil.GeralObrigacoes.addMonths start 3 < asOf)

theorem visits_never_definitive (start asOf : Date) (u : Bool) :
    becomesDefinitive .visitas start asOf u = false := rfl

/-- Exactly three months is not yet "mais de três meses". -/
theorem three_months_not_enough :
    becomesDefinitive .hospital ⟨2024, 1, 15⟩ ⟨2024, 4, 15⟩ true = false ∧
    becomesDefinitive .hospital ⟨2024, 1, 15⟩ ⟨2024, 4, 16⟩ true = true := by decide +kernel

/-! ## art. 22 — initiative of the transfer -/

inductive TransferInitiative | director | centralServices | prisoner
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 22 n.º 3, with art. 257 (vigor 1900-01-01). The director
forwards a prisoner's request to the director-general within 15 days, counted under the CPA. -/
def forwardDays : Nat := 15

def forwardedInTime (daysTaken : Nat) : Prop := daysTaken ≤ forwardDays

/-- Source: DL 51/2011 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Prior hearing when the transfer is not the
prisoner's own initiative, unless well-founded order and security reasons oppose it. -/
def hearingRequired (i : TransferInitiative) (securityBars : Bool) : Bool :=
  i != .prisoner && !securityBars

/-- Source: DL 51/2011 [anexo] art. 22 n.º 5 (vigor 1900-01-01). A refused request may be renewed only once six
months have elapsed since the refusal, unless the grounds of the refusal changed. -/
def mayRenew (refusal asOf : Date) (groundsChanged : Bool) : Bool :=
  groundsChanged || decide (Law.Civil.GeralObrigacoes.addMonths refusal 6 ≤ asOf)

theorem renew_before_six_months_needs_change (refusal asOf : Date)
    (h : asOf < Law.Civil.GeralObrigacoes.addMonths refusal 6) :
    mayRenew refusal asOf false = false := by
  simp only [mayRenew, Bool.false_or, decide_eq_false_iff_not]
  intro h'
  exact absurd h' (Nat.not_le_of_lt h)

/-! ## art. 25 — admission on transfer -/

/-- Source: DL 51/2011 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Presentation to the security, sentence and
clinical services within 72 hours of the transfer (hours since arrival for each). -/
def transferPresentHours : Nat := 72

def art25OK (security sentence clinical : Nat) : Prop :=
  security ≤ transferPresentHours ∧ sentence ≤ transferPresentHours ∧ clinical ≤ transferPresentHours

/-- Source: DL 51/2011 [anexo] art. 25 n.º 3 (vigor 1900-01-01). The destination credits the current account with
the amounts stated in the transfer guide. -/
def creditOnTransfer (balance guideAmount : Cents) : Cents := balance + guideAmount

/-! ## art. 28 — medication on transfer; art. 31 n.º 6 — on release -/

/-- Source: DL 51/2011 [anexo] art. 28 n.ºs 1, 4 (vigor 1900-01-01). Eight days of treatment. -/
def medDays : Nat := 8

/-- Source: DL 51/2011 [anexo] art. 28 n.ºs 1, 5 (vigor 1900-01-01). Indispensable medication travels with the
prisoner for at least eight days, except on transfer for hospital admission. -/
def transferMedsOK (indispensable hospitalTransfer : Bool) (daysSupplied : Nat) : Prop :=
  indispensable = true → hospitalTransfer = false → medDays ≤ daysSupplied

/-- Source: DL 51/2011 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Substitution programme: the origin sends the doses
for eight days (n.º 5 does not exclude this paragraph). -/
def substitutionDoseDays (onProgramme : Bool) : Nat := if onProgramme then medDays else 0

theorem hospital_substitution_still_eight :
    substitutionDoseDays true = 8 ∧ transferMedsOK true true 0 := by
  refine ⟨rfl, ?_⟩; intro _ h; cases h

/-- Source: DL 51/2011 [anexo] art. 31 n.º 6 (vigor 2026-03-17). Medication that must not be interrupted is supplied
on release for a period up to eight days. -/
def releaseMedsOK (mustNotInterrupt : Bool) (daysSupplied : Nat) : Prop :=
  if mustNotInterrupt then 0 < daysSupplied ∧ daysSupplied ≤ 8 else daysSupplied = 0

theorem transfer_release_meds_meet_only_at_eight (n : Nat) :
    (transferMedsOK true false n ∧ releaseMedsOK true n) ↔ n = 8 := by
  simp [transferMedsOK, releaseMedsOK, medDays]
  omega

/-! ## art. 31 — release -/

structure Release where
  /-- n.º 1–2: another judicial decision ordering deprivation of liberty is pending. -/
  otherDetentionPending : Bool
  identifiedInPerson : Bool
  /-- n.º 8 -/
  prisonIsland : Nat
  residenceIsland : Nat

/-- Source: DL 51/2011 [anexo] art. 31 n.ºs 1–3 (vigor 2026-03-17). The prisoner leaves only if no other
deprivation of liberty is pending (otherwise the release and the next detention warrant are executed in succession
at the secretariat) and after in-person identification. -/
def walksOut (r : Release) : Bool := !r.otherDetentionPending && r.identifiedInPerson

/-- Source: DL 51/2011 [anexo] art. 31 n.º 8 (vigor 2026-03-17). The DGRSP pays the trip back to the island of
residence when the prison is on another island. -/
def dgrspPaysTransport (r : Release) : Bool := r.prisonIsland != r.residenceIsland

/-! ## arts. 32, 33, 39 — belongings after release -/

/-- Source: DL 51/2011 [anexo] art. 32 n.º 2 and art. 33 n.º 5, with art. 257 (vigor 1900-01-01).
Belongings left behind must be collected within 60 days, read as consecutive; afterwards the TEP is
notified (Código art. 138 n.º 4 i)). -/
def collectDays : Nat := 60

def tepNotifiedUnder32 (daysSinceRelease : Nat) (collected : Bool) : Bool :=
  !collected && decide (collectDays < daysSinceRelease)

/-- Source: DL 51/2011 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Release outside the prison: the officer calls the
secretariat when the guia does not state whether other deprivations of liberty are pending. -/
def callSecretariat (guiaStatesPending : Bool) : Bool := !guiaStatesPending

/-- Source: DL 51/2011 [anexo] art. 39 n.ºs 1–2 (vigor 1900-01-01). Objects and values left behind are abandoned
(seized, inventoried and sent to the TEP) once one year has elapsed since release, unlawful absence or escape. -/
def abandoned (event asOf : Date) : Bool :=
  decide (Law.Civil.GeralObrigacoes.addMonths event 12 ≤ asOf)

/-- For a release on 2024-03-01, on every day from day 61 to 2025-02-28 the TEP has already been
notified under art. 32 n.º 2 while art. 39 does not yet treat the objects as abandoned. A conflict
only if art. 39 also covers the objects deposited under arts. 32 and 33. -/
theorem abandon_vs_collection_window :
    tepNotifiedUnder32 61 false = true ∧
    abandoned ⟨2024, 3, 1⟩ (Date.addDays ⟨2024, 3, 1⟩ 61) = false ∧
    abandoned ⟨2024, 3, 1⟩ ⟨2025, 2, 28⟩ = false ∧
    abandoned ⟨2024, 3, 1⟩ ⟨2025, 3, 1⟩ = true := by decide +kernel

/-- Source: DL 51/2011 [anexo] art. 39 n.º 6 (vigor 1900-01-01). The yearly sale of abandoned goods ends by the end
of January of the following civil year. -/
def saleDeadline (processYear : Nat) : Date := ⟨processYear + 1, 1, 31⟩

inductive AbandonedKind | object | value

inductive Destination | prisonOrSale | treasury
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 39 n.ºs 3–4 (vigor 1900-01-01). Objects declared lost may go to the prison
(or to the yearly sale); abandoned values go to the Treasury. -/
def abandonedDestination : AbandonedKind → Destination
  | .object => .prisonOrSale
  | .value => .treasury

/-! ## art. 47 — meals -/

inductive MealPlace | refectory | directorSet | accommodation
  deriving DecidableEq, Repr

structure MealCase where
  sick : Bool
  /-- disciplinary measure or special security means implying stay in an own space -/
  confinedMeasure : Bool
  directorOrder : Bool
  nightSnack : Bool
  hasRefectory : Bool

/-- Source: DL 51/2011 [anexo] art. 47 n.ºs 1, 3, 4 (vigor 1900-01-01). Meals are taken in the refectory, except
for the n.º 4 cases and the night snack (accommodation), or where there is no refectory (place set by the
director). -/
def mealPlace (c : MealCase) : MealPlace :=
  if c.sick || c.confinedMeasure || c.directorOrder || c.nightSnack then .accommodation
  else if c.hasRefectory then .refectory else .directorSet

/-- Source: DL 51/2011 [anexo] art. 47 n.º 7 (vigor 1900-01-01). Menus are posted at least one week ahead. -/
def menuPostedOK (daysAhead : Nat) : Prop := 7 ≤ daysAhead

/-! ## art. 48 — food from outside -/

inductive FoodEntry
  | weeklyParcel (grams : Nat) (approvedTypes safePackaging : Bool)
  | birthdayCake (grams : Nat) (sliced onBirthdayVisit : Bool)
  | beverage

/-- Source: DL 51/2011 [anexo] art. 48 n.ºs 2, 4, 5, 7 (vigor 1900-01-01). Once a week, packaged food of at most
1 kg per delivery (approved types, safe see-through packaging); on the birthday visit a sliced cake up to 2 kg; no
beverages of any kind. `parcelsThisWeek` counts earlier parcels in the same week. -/
def foodAdmitted (parcelsThisWeek : Nat) : FoodEntry → Bool
  | .weeklyParcel g t p => decide (parcelsThisWeek = 0) && decide (g ≤ 1000) && t && p
  | .birthdayCake g s v => decide (g ≤ 2000) && s && v
  | .beverage => false

theorem second_parcel_refused (k g : Nat) (t p : Bool) (hk : 0 < k) :
    foodAdmitted k (.weeklyParcel g t p) = false := by
  simp [foodAdmitted]; omega

/-! ## art. 63 — notices -/

/-- Source: DL 51/2011 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Hospital admission or serious illness is notified
within 24 hours. -/
def illnessNoticeHours : Nat := 24

def illnessNoticeOK (hoursTaken : Nat) : Prop := hoursTaken ≤ illnessNoticeHours

inductive DeathRecipient
  | art36Persons | ministerioPublico | policia | auditoria | igsj | saude
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 63 n.º 3 a)–f) (vigor 1900-01-01). A death is notified at once to all six. -/
def deathRecipients : List DeathRecipient :=
  [.art36Persons, .ministerioPublico, .policia, .auditoria, .igsj, .saude]

def deathNoticeOK (notifiedAt : DeathRecipient → Option Nat) : Prop :=
  ∀ r ∈ deathRecipients, notifiedAt r = some 0

/-! ## art. 96 — organised sport -/

structure SportCase where
  clinicalOK : Bool       -- renewed yearly
  sentenceServicesOK : Bool
  securityOK : Bool
  vacancy : Bool
  clinicalUrgent : Bool   -- clinical opinion advising immediate admission (n.º 4)

/-- Source: DL 51/2011 [anexo] art. 96 n.ºs 2–4 (vigor 1900-01-01). Admission to a group needs the three favourable
opinions and a vacancy, or a clinical opinion advising immediate admission. -/
def sportAdmitted (c : SportCase) : Bool :=
  c.clinicalOK && c.sentenceServicesOK && c.securityOK && (c.vacancy || c.clinicalUrgent)

/-- Source: DL 51/2011 [anexo] art. 96 n.º 5 (vigor 1900-01-01). Exclusion when unjustified absences reach 25 % of
the monthly sessions (read as `≥`). -/
def sportExcluded (unjustified sessions : Nat) : Bool := decide (0 < sessions ∧ 4 * unjustified ≥ sessions)

def sportExcludedStrict (unjustified sessions : Nat) : Bool := decide (0 < sessions ∧ 4 * unjustified > sessions)

theorem sport_exclusion_readings_differ (u s : Nat) :
    sportExcluded u s ≠ sportExcludedStrict u s ↔ (0 < s ∧ 4 * u = s) := by
  simp only [sportExcluded, sportExcludedStrict, ne_eq, decide_eq_decide]
  omega

/-! ## art. 108 — accreditation of visitors -/

/-- Source: DL 51/2011 [anexo] art. 108 n.º 3, with art. 257 (vigor 1900-01-01). The provisional
guide is valid 30 days, counted under the CPA; the card is issued within the same period. -/
def guideValidDays : Nat := 30

/-- Source: DL 51/2011 [anexo] art. 108 n.ºs 1–4 (vigor 1900-01-01). Visit `n` (1-based) is allowed: the first
freely; the second only with the completed form; later ones with the card, or with the guide while it is valid
(`daysSinceForm` = days since the form was delivered, counted under the CPA). -/
def visitAllowed (n : Nat) (formDelivered hasCard : Bool) (daysSinceForm : Nat) : Bool :=
  if n ≤ 1 then true
  else if n = 2 then formDelivered
  else hasCard || (formDelivered && decide (daysSinceForm ≤ guideValidDays))

/-! ## art. 116 — goods handed in at visits -/

inductive VisitGood
  | food | books | media                        -- n.º 3
  | clothing | electronics (communicates : Bool) | instrument   -- n.º 4
  | money                                        -- n.º 9
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 116 n.ºs 1–4, 9 (vigor 1900-01-01). Goods are handed to the services, never
directly to the prisoner; n.º 3 goods and money freely (within permitted quantities); n.º 4 goods only with the
director's authorisation on the prisoner's request, and electronics only without electronic communication
functions. -/
def goodAccepted (direct : Bool) (withinQuantities directorAuth : Bool) : VisitGood → Bool
  | .food | .books | .media => !direct && withinQuantities
  | .money => !direct
  | .clothing | .instrument => !direct && withinQuantities && directorAuth
  | .electronics c => !direct && withinQuantities && directorAuth && !c

theorem communicating_device_refused (q a : Bool) :
    goodAccepted false q a (.electronics true) = false := by simp [goodAccepted]

/-- Source: DL 51/2011 [anexo] art. 116 n.º 8, with art. 257 (vigor 1900-01-01). Refused goods not
collected go to a person named by the prisoner, and are seized if not collected within 60 days, read
as consecutive. -/
def refusedSeized (daysUncollected : Nat) (collected : Bool) : Bool :=
  !collected && decide (60 < daysUncollected)

/-! ## art. 128 — registered mail -/

/-- Source: DL 51/2011 [anexo] art. 128 n.ºs 1–2 (vigor 1900-01-01). Registered mail is paid from the personal
fund; refused when the prisoner has no balance (literal reading: zero balance). -/
def mailSentLiteral (balance _cost : Cents) : Bool := decide (0 < balance)

/-- The "insufficient balance" reading of art. 128 n.º 2. -/
def mailSentSufficient (balance cost : Cents) : Bool := decide (cost ≤ balance)

theorem mail_balance_readings_differ :
    mailSentLiteral 100 500 = true ∧ mailSentSufficient 100 500 = false := by decide

/-- Source: DL 51/2011 [anexo] art. 128 n.º 3 (vigor 1900-01-01). Receipts handed to the prisoner by the end of the
2nd working day after their arrival (working days elapsed as input). -/
def receiptsOK (workingDaysAfterArrival : Nat) : Prop := workingDaysAfterArrival ≤ 2

/-! ## art. 129 — refused mail -/

inductive RefusedMailFate | returnedAtPrisonerCost | returnedAtPrisonCost | deposited
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 129 n.ºs 1–3, 5 (vigor 1900-01-01). Official mail refused is returned at once
(at the prison's cost); other refused mail is returned at the prisoner's expense if he so wishes, otherwise
deposited. -/
def refusedMailFate (official prisonerWantsReturn : Bool) : RefusedMailFate :=
  if official then .returnedAtPrisonCost
  else if prisonerWantsReturn then .returnedAtPrisonerCost else .deposited

/-- Source: DL 51/2011 [anexo] art. 129 n.º 2 (vigor 1900-01-01). Deposited mail is destroyed after six months. -/
def destroyDate (deposit : Date) : Date := Law.Civil.GeralObrigacoes.addMonths deposit 6

/-- Source: DL 51/2011 [anexo] art. 129 n.ºs 4–5 (vigor 1900-01-01). Mail addressed to another prison is forwarded
at the prison's cost. -/
def forwardAtPrisonCost (addressedElsewhere : Bool) : Bool := addressedElsewhere

/-! ## art. 149 — counts -/

inductive CountMoment | opening | lunch | nightClosing
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 149 n.º 1 (vigor 1900-01-01). The three regular counts. -/
def regularCounts : List CountMoment := [.opening, .lunch, .nightClosing]

/-- Source: DL 51/2011 [anexo] art. 149 n.ºs 2, 6 (vigor 1900-01-01). A count is signed by the guards who made it;
at a shift change by members of both shifts. -/
def countSignedOK (shiftChange signedOutgoing signedIncoming : Bool) : Bool :=
  if shiftChange then signedOutgoing && signedIncoming else signedOutgoing || signedIncoming

/-- Source: DL 51/2011 [anexo] art. 149 n.º 3 (vigor 1900-01-01). Accommodation changes kept at least one year. -/
def accommodationLogKeptOK (record purge : Date) : Prop :=
  Law.Civil.GeralObrigacoes.addMonths record 12 ≤ purge

/-- Source: DL 51/2011 [anexo] art. 149 n.º 7 (vigor 1900-01-01). Night check through the peephole; opening the cell
only if that is unworkable, with two officers present, and then recorded. -/
def nightCheckOK (viaPeephole peepholeWorkable : Bool) (officers : Nat) (recorded : Bool) : Bool :=
  if viaPeephole then true else !peepholeWorkable && decide (2 ≤ officers) && recorded

/-! ## art. 155 — video surveillance -/

inductive Retention | days30 | months6 | untilJudicialOrder
  deriving DecidableEq, Repr

def Retention.rank : Retention → Nat
  | .days30 => 0 | .months6 => 1 | .untilJudicialOrder => 2

/-- Source: DL 51/2011 [anexo] art. 155 n.ºs 2–3 (vigor 1900-01-01). Images are kept 30 days; six months when
coercive means were used or reports were filed; until a judicial order when they may prove a crime or a complaint
is filed after a coercive-means / report case. -/
def retention (crimeEvidence coerciveOrReport complaint : Bool) : Retention :=
  if crimeEvidence || (coerciveOrReport && complaint) then .untilJudicialOrder
  else if coerciveOrReport then .months6 else .days30

theorem retention_monotone_in_report (e c : Bool) :
    (retention e false c).rank ≤ (retention e true c).rank := by
  cases e <;> cases c <;> decide

inductive Viewer
  | directorGeral | director | chefeGuardas | authorisedByDG | auditoria | igsj | legalRight | other
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 155 n.º 5 (vigor 1900-01-01). Who may access the recordings. -/
def mayView : Viewer → Bool
  | .other => false
  | _ => true

inductive Area | common | surrounding | cell
  deriving DecidableEq, Repr

/-- Source: DL 51/2011 [anexo] art. 155 n.º 1 (vigor 1900-01-01). Cameras only in common spaces and the surrounding
area. -/
def cameraAllowed : Area → Bool
  | .cell => false
  | _ => true

/-! ## art. 159 — handcuffs -/

/-- Source: DL 51/2011 [anexo] art. 159 n.º 2 (vigor 1900-01-01). After one hour of handcuffing, if still needed,
the clinical services are contacted. -/
def contactClinic (minutesHandcuffed : Nat) (stillNeeded : Bool) : Bool :=
  stillNeeded && decide (60 ≤ minutesHandcuffed)

/-! ## art. 169 — consultation of the disciplinary file -/

structure DocCase where
  thirdPartyIrrelevant : Bool   -- n.º 2
  securityRisk : Bool           -- n.º 3
  preparatory : Bool            -- n.º 4
  decisionTaken : Bool
  archived : Bool
  daysSinceDrafted : Nat
  directorNoInconvenience : Bool

/-- Source: DL 51/2011 [anexo] art. 169 n.ºs 2–3 (vigor 1900-01-01). Whether information must be redacted first. -/
def mustRedact (d : DocCase) : Bool := d.thirdPartyIrrelevant || d.securityRisk

/-- Source: DL 51/2011 [anexo] art. 169 n.ºs 1, 4 (vigor 1900-01-01). A preparatory document can be consulted once
the decision is taken, the file archived or one year (365 days) has run since it was drafted; before that only if
the director sees no inconvenience. Other documents can be consulted (after redaction). -/
def mayConsult (d : DocCase) : Bool :=
  !d.preparatory || d.decisionTaken || d.archived || decide (365 ≤ d.daysSinceDrafted) || d.directorNoInconvenience

theorem consult_after_one_year (d : DocCase) (h : 365 ≤ d.daysSinceDrafted) : mayConsult d = true := by
  simp [mayConsult, h]

end Law.Acts.DL_51_2011.P013
