import Law.Common

/-!
# Lei 158/2015 (recognition and execution of custodial sentences, alternative sanctions and parole decisions in the
# EU) — batch 013: arts. 1, 2, 3, 8, 10, 16-A, 17, 19, 20, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33, 34, 35

Formalized (all 21 articles; nothing is triaged):
* art. 1 n.º 3: an unpaid fine or a confiscation order is no bar to transmission (folded into `art8_transmissible`).
* art. 2: the definitions of «condenação», «sentença» (title II) and «sanção alternativa» (title III) as predicates.
* art. 3: the list of 32 offence categories exempt from double criminality when punishable in the issuing State by a
  maximum of at least three years; otherwise the facts must also be an offence under Portuguese law.
* art. 8: when Portugal may transmit a sentence (person in Portugal or in the executing State, consent subject to
  art. 10 n.º 5, the three admissible executing States, the n.º 2 waiver of the executing State's consent, one State at
  a time).
* art. 10: when the person's consent is needed, the Polish derogation (n.º 6), the 10-day period to give an opinion.
* art. 16-A: the recognition procedure deadlines (10 days opposition, 10 days written pleadings, 5 days appeal to the
  STJ and reply, 5 + 5 days relator / vistos) and the rule that recognition may be refused only on an art. 17 ground.
* art. 17: the mandatory refusal grounds a)–l), the n.º 2 fiscal carve-out, the n.º 4 duty to consult first.
* art. 19: grounds for postponing recognition (incomplete certificate within a fixed 30–60-day period, translation).
* art. 20: the 90-day deadline from receipt, unless there is a ground for postponement.
* art. 23: transfer within 30 days of the final decision; after unforeseen circumstances, within 10 days of the new date.
* art. 24: transit authorisation (certificate copy + request; air transport without planned stop; 72 hours after an
  unplanned landing; postponement until a requested translation arrives).
* art. 25: the speciality rule and its exceptions a)–g); 45 days after final extinction; 30 days for the issuing
  State's consent, which is mandatory where an EAW surrender obligation exists.
* art. 26: when this law applies to sentences following a European arrest warrant.
* arts. 28, 34: the competent Portuguese authorities (transmission; recognition and execution) by decision type.
* art. 29: the two admissible destinations for alternative sanctions / parole decisions.
* art. 30: one executing State at a time; measures that may appear on the certificate.
* arts. 31, 32: loss and recovery of Portuguese competence for supervision.
* art. 33: withdrawal of the certificate before supervision starts; 10 days in the n.º 2 case.
* art. 35: mandatory vs optional recognition in Portugal, refusal, postponement within a 30–60-day period.

Modelling choices and readings:
* Periods in "dias" are calendar days counted with `Date.toDays`; a deadline of `k` days from `t` is met by an act on
  a day `≤ t + k`. Art. 1 n.º 5 makes the CPP subsidiary; its rules on counting are not expanded.
* Judgments of the competent authority ("prazo razoável" chosen within 30–60 days, "contrária ao princípio ne bis in
  idem", "circunstâncias imprevistas", "razões excecionais") are Bool inputs; the 30–60 window is checked.
* art. 3 n.º 1: the maximum penalty is an input in months; "não inferior a três anos" is `≥ 36`.
* art. 8 n.º 2 joins a) and b) with "e ou": read as "or" (either condition, plus reciprocity, waives prior consent).
* art. 10 n.º 6: "antes de decorrido um período de cinco anos a contar de 5 de dezembro de 2011" is read as a sentence
  dated before 2016-12-05; the derogation is spent for later sentences (`art10_poland_spent`). Poland's notification
  ending it early is an input.
* art. 17 n.º 1 h): "menos de seis meses de pena" at receipt is computed from the end date of the sentence and the
  receipt date plus six calendar months (day clamped to the month's length).
* art. 17 n.º 1 starts "A autoridade competente recusa": the grounds are encoded as mandatory.
* art. 25 n.º 2 a): the exception holds if the person returned after leaving, or could leave and is still in Portugal
  after the 45th day from final extinction of criminal responsibility.
* art. 32 n.º 1 joins b) and c) with "e": read as alternative triggers (each one alone restores competence).
* art. 33 n.º 3: the 10-day limit applies to "a decisão referida no número anterior" (n.º 2) only; a withdrawal under
  n.º 1 has no stated deadline. Encoded literally.
* art. 34: the competent court exists only when the person has residence in Portugal on one of the two bases of
  art. 35 n.º 1 / n.º 2; otherwise `none`.

Notes (not findings):
* art. 8 n.º 1 a) requires "nacional e ... residência legal e habitual", while art. 10 n.º 5 a) dispenses with consent
  for the State "de que a pessoa condenada é nacional e no qual vive"; the wording differs but the text of the
  Framework Decision has the same split. `art10_5a_not_art8_1a` just shows the two predicates are distinct inputs.
* art. 25 n.º 2 e) removes speciality protection whenever the person consented to the transfer
  (`art25_consent_removes_speciality`); this follows the text and is not treated as a finding.
* art. 29 n.º 2 repeats "à autoridade, à autoridade competente" and art. 35 n.º 4 has the 30–60 period fixed by the
  authority "para a execução" although n.º 1 speaks of recognition: drafting slips that change nothing.
* art. 33: the n.º 1 withdrawal has no deadline even when n.º 2 information was also received (`art33_n1_no_deadline`).

Findings: none.

Left out: the purely descriptive parts of art. 1 (object, mutual recognition), translation / language duties and
communications "sem demora" (arts. 8 n.º 5, 7; 20 n.º 1, 3; 30 n.º 2–5, 8; 31 n.º 2; 32 n.º 4–5), the formalities of
consent (art. 10 n.º 2–4, 8–9) and of the art. 25 n.º 3 renunciation. Cross-references to arts. 16, 27, 36, 40, 41, 44
of this law, to Leis 65/2003, 88/2009, 93/2009 and to the Framework Decisions are taken as Bool inputs, not expanded.
-/

namespace Law.Acts.Lei_158_2015.P013

open Law

/-- Act `act` happens no later than `k` calendar days after `start`. -/
def withinDays (start act : Date) (k : Nat) : Bool := act.toDays ≤ start.toDays + k

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- A "prazo razoável, entre 30 a 60 dias" fixed by the Portuguese authority. -/
def reasonableWindow (fixedDays : Nat) : Bool := 30 ≤ fixedDays && fixedDays ≤ 60

/-! ## Art. 2 — definitions -/

/-- Kinds of penal sanction relevant to the definitions. -/
inductive SanctionKind | prison | otherDeprivation | pecuniary | other
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 2 n.º 1 a) (vigor 2019-10-12). «Condenação»: a custodial penalty or security
measure (fixed or indeterminate term) for a criminal offence imposed in criminal proceedings. -/
def art2_condenacao (k : SanctionKind) (criminalOffence inCriminalProceedings : Bool) : Bool :=
  (k == .prison || k == .otherDeprivation) && criminalOffence && inCriminalProceedings

/-- Source: Lei 158/2015 [decreto] art. 2 n.º 1 d) (vigor 2019-10-12). «Sentença» (title II): a final decision or a court
order of the issuing State imposing a «condenação» on a natural person. -/
def art2_sentenca (finalOrCourtOrder naturalPerson imposesCondenacao : Bool) : Bool :=
  finalOrCourtOrder && naturalPerson && imposesCondenacao

/-- Source: Lei 158/2015 [decreto] art. 2 n.º 2 h) (vigor 2019-10-12). «Sanção alternativa»: neither prison, nor other
deprivation of liberty, nor a pecuniary sanction, and it imposes duties or rules of conduct. -/
def art2_sancaoAlternativa (k : SanctionKind) (imposesDuties : Bool) : Bool :=
  k == .other && imposesDuties

theorem art2_alternative_not_condenacao (k : SanctionKind) (d c p : Bool) :
    art2_sancaoAlternativa k d = true → art2_condenacao k c p = false := by
  cases k <;> simp [art2_sancaoAlternativa, art2_condenacao]

/-! ## Art. 3 — double criminality -/

/-- Source: Lei 158/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). No double-criminality check when the offence is in
one of the 32 listed categories a)–ff) and the issuing State's maximum penalty is at least three years. -/
def art3_exemptFromDualCriminality (listedCategory : Bool) (maxPenaltyMonths : Nat) : Bool :=
  listedCategory && decide (36 ≤ maxPenaltyMonths)

/-- Source: Lei 158/2015 [decreto] art. 3 n.º 1 e n.º 2 (vigor 1900-01-01). The double-criminality condition: met if
exempt under n.º 1, otherwise the facts must also be an offence punishable under Portuguese law (whatever their
elements or qualification abroad). -/
def art3_criminalityConditionMet (listedCategory : Bool) (maxPenaltyMonths : Nat) (offenceInPortugal : Bool) : Bool :=
  art3_exemptFromDualCriminality listedCategory maxPenaltyMonths || offenceInPortugal

/-- The three-year cliff: a listed offence punishable by up to 35 months still needs double criminality. -/
theorem art3_cliff :
    art3_criminalityConditionMet true 35 false = false ∧ art3_criminalityConditionMet true 36 false = true := by
  decide

/-! ## Arts. 1 n.º 3, 8 and 10 — transmission by Portugal (title II) -/

/-- Relationship between the sentenced person and a candidate executing State. -/
structure Destination where
  national : Bool
  legalHabitualResidence : Bool
  /-- will be returned there after serving the sentence (expulsion / deportation measure) -/
  deportedThere : Bool
  /-- "vive" there (art. 10 n.º 5 a)) -/
  livesThere : Bool
  /-- fled or returned there because of the criminal proceedings / conviction (art. 10 n.º 5 c)) -/
  fledThere : Bool
  /-- 5 years' lawful uninterrupted residence and a permanent right of residence there (art. 8 n.º 2 a), n.º 3) -/
  fiveYearsPermanent : Bool
  deriving Repr

/-- Source: Lei 158/2015 [decreto] art. 10 n.º 5 e n.º 6 (vigor 1900-01-01). Consent is not needed when the sentence goes
to the State of nationality where the person lives (not for Poland, for sentences dated before 2016-12-05, unless
Poland notified the end of the derogation), to the State of deportation, or to the State the person fled to. -/
def art10_consentDispensed (d : Destination) (toPoland : Bool) (sentenceDate : Date) (polandEndedDerogation : Bool) :
    Bool :=
  let polandBlock := toPoland && decide (sentenceDate < ⟨2016, 12, 5⟩) && !polandEndedDerogation
  (d.national && d.livesThere && !polandBlock) || d.deportedThere || d.fledThere

/-- Source: Lei 158/2015 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Transmission requires the person's consent, save in
the n.º 5 cases. -/
def art10_consentConditionMet (consented : Bool) (d : Destination) (toPoland : Bool) (sentenceDate : Date)
    (polandEndedDerogation : Bool) : Bool :=
  consented || art10_consentDispensed d toPoland sentenceDate polandEndedDerogation

/-- Source: Lei 158/2015 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Where consent is dispensed and the person is still in
Portugal, the opinion may be given within 10 days of the notification. -/
def art10_opinionInTime (notified given : Date) : Bool := withinDays notified given 10

/-- Source: Lei 158/2015 [decreto] art. 8 n.º 1 e n.º 2 (vigor 2019-10-12). Admissible executing State: a) nationality and
legal habitual residence; b) nationality and deportation there; c) any other State whose authority consents — prior
consent waived, under reciprocity, if a) five years' residence with permanent right "e ou" b) nationality. -/
def art8_admissibleState (d : Destination) (stateConsents reciprocity : Bool) : Bool :=
  let a := d.national && d.legalHabitualResidence
  let b := d.national && d.deportedThere
  let waiver := reciprocity && (d.fiveYearsPermanent || (!a && !b && d.national))
  a || b || stateConsents || waiver

/-- Source: Lei 158/2015 [decreto] art. 8 n.º 1 e n.º 6 (vigor 2019-10-12); art. 1 n.º 3 (vigor 2019-10-12). Portugal may
transmit the sentence with the certificate if the person is in Portugal or in the executing State, the consent
condition of art. 10 holds, the State is admissible and only one State is addressed; an unpaid fine or a confiscation
order is no impediment. -/
def art8_transmissible (inPortugalOrExecState consented : Bool) (d : Destination) (toPoland : Bool) (sentenceDate : Date)
    (polandEndedDerogation stateConsents reciprocity withCertificate : Bool) (statesAddressed : Nat)
    (_unpaidFineOrConfiscation : Bool) : Bool :=
  inPortugalOrExecState && art10_consentConditionMet consented d toPoland sentenceDate polandEndedDerogation &&
    art8_admissibleState d stateConsents reciprocity && withCertificate && statesAddressed == 1

theorem art1_fine_no_impediment (i c : Bool) (d : Destination) (p : Bool) (t : Date) (e s r w : Bool) (n : Nat) :
    art8_transmissible i c d p t e s r w n true = art8_transmissible i c d p t e s r w n false := rfl

/-- Without the person's consent, transmission is possible only in an art. 10 n.º 5 case. -/
theorem art8_noConsent_needs_art10_5 (i : Bool) (d : Destination) (p : Bool) (t : Date) (e s r w : Bool) (n : Nat)
    (f : Bool) (h : art8_transmissible i false d p t e s r w n f = true) :
    art10_consentDispensed d p t e = true := by
  simp [art8_transmissible, art10_consentConditionMet] at h
  exact h.1.1.1.2

/-- The Polish derogation is spent for sentences dated on or after 2016-12-05. -/
theorem art10_poland_spent (d : Destination) (t : Date) (e : Bool) (h : ¬ t < ⟨2016, 12, 5⟩) :
    art10_consentDispensed d true t e = art10_consentDispensed d false t e := by
  simp [art10_consentDispensed, h]

/-- Art. 10 n.º 5 a) ("vive") and art. 8 n.º 1 a) ("residência legal e habitual") are distinct conditions. -/
theorem art10_5a_not_art8_1a :
    let d : Destination := ⟨true, false, false, true, false, false⟩
    art10_consentDispensed d false ⟨2020, 1, 1⟩ false = true ∧ art8_admissibleState d false false = false := by
  decide

/-! ## Art. 16-A — recognition procedure in Portugal -/

/-- Source: Lei 158/2015 [decreto] art. 16-A n.º 1 e n.º 2 (vigor 2019-10-12). The person is notified to oppose within 10
days, unless he consented to or requested the transmission (then only the defence counsel is notified). -/
def art16A_oppositionInTime (consentedOrRequested : Bool) (notified filed : Date) : Bool :=
  !consentedOrRequested && withinDays notified filed 10

/-- Source: Lei 158/2015 [decreto] art. 16-A n.º 1 e n.º 3 (vigor 2019-10-12). Opposition may rest only on an art. 17
ground, and recognition may be refused only if such a ground is upheld. -/
def art16A_recognised (art17GroundUpheld : Bool) : Bool := !art17GroundUpheld

/-- Source: Lei 158/2015 [decreto] art. 16-A n.º 4 (vigor 2019-10-12). Where there is opposition, written pleadings within
10 days of the notification. -/
def art16A_pleadingsInTime (notified filed : Date) : Bool := withinDays notified filed 10

/-- Source: Lei 158/2015 [decreto] art. 16-A n.º 5 (vigor 2019-10-12). Appeal to the STJ (and the reply) within 5 days of
the notification to the Ministério Público and the defence counsel. -/
def art16A_appealInTime (notified filed : Date) : Bool := withinDays notified filed 5

/-- Source: Lei 158/2015 [decreto] art. 16-A n.º 6 (vigor 2019-10-12). At the STJ: 5 days with the relator, then 5 days of
simultaneous vistos; total days before the conference. -/
def art16A_stjDays : Nat := 5 + 5

/-! ## Art. 17 — refusal grounds -/

/-- Facts relevant to art. 17 n.º 1. -/
structure RefusalFacts where
  certificateDefective : Bool
  /-- the period (in days) fixed to complete or correct the certificate, and whether it lapsed without correction -/
  fixedPeriod : Nat
  periodLapsedUncorrected : Bool
  art8CriteriaMet : Bool
  neBisInIdem : Bool
  /-- art. 3 data for ground d) -/
  listedCategory : Bool
  maxPenaltyMonths : Nat
  offenceInPortugal : Bool
  /-- n.º 2: the only difference is the type of tax / customs / exchange regulation -/
  onlyFiscalTypeDifference : Bool
  timeBarred : Bool
  immunity : Bool
  underAgeOfCriminalResponsibility : Bool
  /-- h): receipt date and the date the sentence would end -/
  received : Date
  sentenceEnds : Date
  /-- i): absent from trial, and whether one of the guarantees i)–iii) is certified -/
  absentFromTrial : Bool
  trialGuaranteeCertified : Bool
  /-- j): art. 25 n.º 4 request made and the issuing State refused consent -/
  specialityConsentRefused : Bool
  /-- k): medical / psychiatric measure not executable in Portugal -/
  measureNotExecutable : Bool
  /-- l): offence committed wholly, largely or essentially in Portugal (n.º 3 case-by-case judgment for partial cases) -/
  territorial : Bool
  deriving Repr

/-- Source: Lei 158/2015 [decreto] art. 17 n.º 1 h) (vigor 2019-10-12). Fewer than six months of the penalty remain at
the moment the sentence is received. -/
def art17_lessThanSixMonths (received sentenceEnds : Date) : Bool := decide (sentenceEnds < addMonths received 6)

/-- Source: Lei 158/2015 [decreto] art. 17 n.º 1 d) e n.º 2 (vigor 2019-10-12). Ground d): only in an art. 3 n.º 2 case,
the facts are not an offence under Portuguese law; a mere difference in tax, customs or exchange regulation is no
ground. -/
def art17_groundD (f : RefusalFacts) : Bool :=
  !art3_exemptFromDualCriminality f.listedCategory f.maxPenaltyMonths && !f.offenceInPortugal &&
    !f.onlyFiscalTypeDifference

/-- Source: Lei 158/2015 [decreto] art. 17 n.º 1 (vigor 2019-10-12). The authority refuses recognition and execution when
any ground a)–l) holds (a): defective certificate not corrected in the period of 30–60 days fixed by the authority). -/
def art17_refuse (f : RefusalFacts) : Bool :=
  (f.certificateDefective && reasonableWindow f.fixedPeriod && f.periodLapsedUncorrected) ||
  !f.art8CriteriaMet || f.neBisInIdem || art17_groundD f || f.timeBarred || f.immunity ||
  f.underAgeOfCriminalResponsibility || art17_lessThanSixMonths f.received f.sentenceEnds ||
  (f.absentFromTrial && !f.trialGuaranteeCertified) || f.specialityConsentRefused || f.measureNotExecutable ||
  f.territorial

/-- Source: Lei 158/2015 [decreto] art. 17 n.º 4 (vigor 2019-10-12). Prior consultation of the issuing State is required
before refusing on grounds a), b), c), i), k) or l). -/
def art17_consultationRequired (f : RefusalFacts) : Bool :=
  (f.certificateDefective && f.periodLapsedUncorrected) || !f.art8CriteriaMet || f.neBisInIdem ||
  (f.absentFromTrial && !f.trialGuaranteeCertified) || f.measureNotExecutable || f.territorial

/-- Ground d) can never apply to a listed offence punishable by at least three years. -/
theorem art17_groundD_not_for_listed (f : RefusalFacts) (h : f.listedCategory = true) (hm : 36 ≤ f.maxPenaltyMonths) :
    art17_groundD f = false := by
  simp [art17_groundD, art3_exemptFromDualCriminality, h, hm]

/-- The six-month cliff (receipt 2025-01-10): ending 2025-07-09 refuses, ending 2025-07-10 does not. -/
theorem art17_h_cliff :
    art17_lessThanSixMonths ⟨2025, 1, 10⟩ ⟨2025, 7, 9⟩ = true ∧
    art17_lessThanSixMonths ⟨2025, 1, 10⟩ ⟨2025, 7, 10⟩ = false := by decide

/-! ## Arts. 19 and 20 — postponement and the 90-day deadline -/

/-- Source: Lei 158/2015 [decreto] art. 19 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). Recognition may be postponed while a
defective certificate is being corrected within a fixed 30–60-day period, when a translation was requested immediately
after receipt, or while Portugal makes the translation at its own expense for exceptional reasons. -/
def art19_postponementGround (certificateDefective : Bool) (fixedPeriod : Nat) (stillWithinPeriod : Bool)
    (translationRequestedImmediately portugalTranslating : Bool) : Bool :=
  (certificateDefective && reasonableWindow fixedPeriod && stillWithinPeriod) || translationRequestedImmediately ||
    portugalTranslating

/-- Source: Lei 158/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Absent a ground for postponement, the final decision
is due within 90 days of receipt of the sentence and certificate. -/
def art20_decisionInTime (postponed : Bool) (received decided : Date) : Bool :=
  postponed || withinDays received decided 90

theorem art20_postponed_no_deadline (r d : Date) : art20_decisionInTime true r d = true := rfl

/-! ## Arts. 23 and 24 — transfer and transit -/

/-- Source: Lei 158/2015 [decreto] art. 23 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Transfer on the agreed date and within
30 days of the final decision; if unforeseen circumstances prevent it, within 10 days of the newly agreed date. -/
def art23_transferInTime (finalDecision transfer : Date) (unforeseen : Bool) (newAgreedDate : Date) : Bool :=
  if unforeseen then withinDays newAgreedDate transfer 10 else withinDays finalDecision transfer 30

/-- Source: Lei 158/2015 [decreto] art. 24 n.º 1, n.º 7 e n.º 9 (vigor 1900-01-01). Transit may be granted once a certificate
copy and request are received (not needed for air transport with no planned stop; after an unplanned landing the
information is due within 72 hours); the decision may wait for a requested translation. -/
def art24_transitDecidable (certificateAndRequest airNoPlannedStop unplannedLanding : Bool) (hoursSinceLanding : Nat)
    (translationRequested translationReceived : Bool) : Bool :=
  let docs := if airNoPlannedStop then !unplannedLanding || (certificateAndRequest && hoursSinceLanding ≤ 72)
              else certificateAndRequest
  docs && (!translationRequested || translationReceived)

/-! ## Art. 25 — speciality -/

/-- Source: Lei 158/2015 [decreto] art. 25 n.º 2 a) (vigor 1900-01-01). Lapse of protection: the person returned after
leaving, or could leave and stayed beyond the 45th day after final extinction of criminal responsibility. -/
def art25_stayedOrReturned (returned couldLeave stillHere : Bool) (extinction today : Date) : Bool :=
  returned || (couldLeave && stillHere && decide (extinction.toDays + 45 < today.toDays))

/-- Source: Lei 158/2015 [decreto] art. 25 n.º 1 e n.º 2 (vigor 1900-01-01). The transferred person is protected against
prosecution, conviction or detention for an earlier, different offence unless one of the exceptions a)–g) holds. -/
def art25_protected (stayedOrReturned notCustodialOffence noRestrictiveMeasure nonCustodialSanction consentedTransfer
    renounced issuingStateConsented : Bool) : Bool :=
  !(stayedOrReturned || notCustodialOffence || noRestrictiveMeasure || nonCustodialSanction || consentedTransfer ||
    renounced || issuingStateConsented)

/-- Source: Lei 158/2015 [decreto] art. 25 n.º 5 e n.º 6 (vigor 1900-01-01). The issuing State's consent is due within 30
days of receipt of the request, and must be given where there is an EAW surrender obligation. -/
def art25_consentReplyInTime (received replied : Date) : Bool := withinDays received replied 30

/-- Source: Lei 158/2015 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Consent is mandatory under an EAW surrender
obligation. -/
def art25_consentMandatory (eawSurrenderObligation : Bool) : Bool := eawSurrenderObligation

theorem art25_consent_removes_speciality (a b c d r g : Bool) : art25_protected a b c d true r g = false := by
  simp [art25_protected]

/-! ## Art. 26 — sentences following a European arrest warrant -/

/-- Source: Lei 158/2015 [decreto] art. 26 (vigor 1900-01-01). This law applies (as far as compatible with Lei 65/2003)
to an EAW for execution when the person is in, is a national or resident of, the executing State which undertakes to
execute; or to an EAW for prosecution of a national or resident with a return guarantee. -/
def art26_applies (eawForExecution inExecState nationalOrResident undertakesExecution eawForProsecution
    returnCondition : Bool) : Bool :=
  (eawForExecution && inExecState && nationalOrResident && undertakesExecution) ||
  (eawForProsecution && nationalOrResident && returnCondition)

/-! ## Title III — alternative sanctions and parole decisions -/

/-- Type of decision under title III. -/
inductive DecisionType | alternativeSanction | parole
  deriving DecidableEq, Repr

/-- Portuguese authorities. -/
inductive Authority
  | mpConvictingCourt | mpSentenceEnforcementCourt | relacao | localCriminalCourt | sentenceEnforcementCourt
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 28 (vigor 2019-10-12). Transmitting authority: the Ministério Público at the
convicting court (alternative sanctions) or at the sentence-enforcement court (parole decisions). -/
def art28_transmittingAuthority : DecisionType → Authority
  | .alternativeSanction => .mpConvictingCourt
  | .parole => .mpSentenceEnforcementCourt

/-- Source: Lei 158/2015 [decreto] art. 29 n.º 1 e n.º 2 (vigor 2019-10-12). Portugal may transmit to the State of legal
habitual residence if the person returned or intends to return there, or, at the person's request, to another State
whose authority consents. -/
def art29_mayTransmit (legalHabitualResidenceThere returnedOrIntends personRequested stateConsents : Bool) : Bool :=
  (legalHabitualResidenceThere && returnedOrIntends) ||
  (!legalHabitualResidenceThere && personRequested && stateConsents)

/-- Source: Lei 158/2015 [decreto] art. 30 n.º 1, n.º 6 e n.º 7 (vigor 2019-10-12). The certificate accompanies the
decision, it may list a measure only if it is in art. 27 n.º 1 or notified by the executing State as one it will
supervise, and only one executing State is addressed at a time. -/
def art30_transmissionValid (withCertificate : Bool) (measures : List (Bool × Bool)) (statesAddressed : Nat) : Bool :=
  withCertificate && measures.all (fun (inArt27n1, notified) => inArt27n1 || notified) && statesAddressed == 1

/-- Source: Lei 158/2015 [decreto] art. 31 n.º 1 e art. 32 n.º 1 (vigor 2019-10-12). Portugal loses supervision
competence once the executing State has recognised the decision and informed Portugal, and recovers it on withdrawal of
the certificate (art. 33), on a subsequent decision the executing State declined to take, or on termination under
art. 44. -/
def art32_portugalCompetent (recognisedAndInformed withdrawalNotified declinedSubsequentDecision art44Termination
    transferredBack : Bool) : Bool :=
  !recognisedAndInformed || withdrawalNotified || declinedSubsequentDecision || art44Termination || transferredBack

/-- Source: Lei 158/2015 [decreto] art. 32 n.º 2 e n.º 3 (vigor 1900-01-01). With new criminal proceedings in Portugal the
issuing authority may ask for competence back; once transferred, it must reassume it. -/
def art32_mayRequestBack (newProceedingsInPortugal : Bool) : Bool := newProceedingsInPortugal

theorem art31_loses_competence : art32_portugalCompetent true false false false false = false := rfl

/-- Source: Lei 158/2015 [decreto] art. 33 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). The certificate may be withdrawn before
supervision starts, after information on the maximum custodial term (n.º 1, no deadline) or on adaptation of the measure
(n.º 2, decision within 10 days of receipt of that information). -/
def art33_mayWithdraw (supervisionStarted maxTermInfo : Bool) (adaptationInfo : Option Date) (decided : Date) : Bool :=
  !supervisionStarted &&
    (maxTermInfo || match adaptationInfo with
      | some r => withinDays r decided 10
      | none => false)

theorem art33_n1_no_deadline (r d : Date) : art33_mayWithdraw false true (some r) d = true := by
  simp [art33_mayWithdraw]

/-- Basis of residence in Portugal for title III recognition. -/
inductive ResidenceBasis | legalHabitual | otherEU | none
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 34 n.º 1, n.º 2 e n.º 3 (vigor 2019-10-12). Recognition: the Relação of the
residence area; execution and supervision: the local criminal court (alternative sanctions) or the sentence-enforcement
court (parole) of the residence area; no competent court without residence in Portugal. -/
def art34_competent (basis : ResidenceBasis) (t : DecisionType) : Option (Authority × Authority) :=
  match basis with
  | .none => none
  | _ => some (.relacao, match t with
      | .alternativeSanction => .localCriminalCourt
      | .parole => .sentenceEnforcementCourt)

/-- Outcome of the art. 35 decision. -/
inductive Recognition | mustRecognise | mayRecognise | refuse | notApplicable
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 35 n.º 1, n.º 2 e n.º 3 (vigor 2019-10-12). Recognition is due if the person has
legal habitual residence in Portugal and returned or intends to return; optional if residence on another EU-law basis
and the person asked for transmission to Portugal; refused if an art. 36 ground is invoked. -/
def art35_recognition (basis : ResidenceBasis) (returnedOrIntends requestedTransmission art36GroundInvoked : Bool) :
    Recognition :=
  match basis with
  | .legalHabitual =>
      if !returnedOrIntends then .notApplicable else if art36GroundInvoked then .refuse else .mustRecognise
  | .otherEU =>
      if !requestedTransmission then .notApplicable else if art36GroundInvoked then .refuse else .mayRecognise
  | .none => .notApplicable

/-- Source: Lei 158/2015 [decreto] art. 35 n.º 4 (vigor 2019-10-12). Postponement while a defective certificate is being
corrected, within a period of 30–60 days fixed by the Portuguese authority. -/
def art35_mayPostpone (certificateDefective : Bool) (fixedPeriod : Nat) (stillWithinPeriod : Bool) : Bool :=
  certificateDefective && reasonableWindow fixedPeriod && stillWithinPeriod

/-- Every case in which art. 35 calls for a decision has a competent court under art. 34. -/
theorem art35_has_competent_court (b : ResidenceBasis) (r q g : Bool) (t : DecisionType)
    (h : art35_recognition b r q g ≠ .notApplicable) : (art34_competent b t).isSome = true := by
  cases b <;> simp_all [art35_recognition, art34_competent]

end Law.Acts.Lei_158_2015.P013
