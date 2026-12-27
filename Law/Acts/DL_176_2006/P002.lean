import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares
import Law.Saude.Medicamento

/-!
# Estatuto do Medicamento (DL 176/2006): traditional-use registration, advertising duties, pharmacovigilance,
# PSUR single assessment, non-interventional safety studies, recalls, retention periods

## Articles formalized
142 (content of the application for traditional-use registration, 30/15-year proof, referral to the Committee),
144 (n.os 1, 3 and 4: exemptions for Community-list substances; 3-month deadline after withdrawal from the list),
156 (n.os 2 b), 3, 4, 5: five-year record retention, 15-day transmission, solidary liability without fault),
159 (sponsorship disclosure, five-year retention, 30-day benefit communication, 30-day validation, tacit validity,
definition and exclusions of "benefício"), 164 (n.os 3, 4), 170-B (n.os 1, 3, 5), 171 (n.os 1 c), d), 2, 3),
172 (n.os 4, 7), 173-C (n.os 2 to 5), 175-C (n.os 1, 3, 4, 6), 175-E (n.os 2, 3), 178 (n.os 4, 5, 6, 7),
198 (n.º 4), 202 (n.os 7, 8).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos, obedecendo o seu cômputo ao disposto no artigo
  279.º do Código Civil» (art. 196 n.º 1). Month and year periods use `addMonths` from
  `Law.Saude.Medicamento` (CC art. 279 c)).
* The periods for an act end on `actEnd` (days) or `Law.Prazos.passaFim` (months): an end on a
  Sunday or a holiday moves to the first working day (CC art. 279 e)), and a Saturday counts as
  one. The calendar is the national one, without the four holidays suspended from 2013 to 2015
  (`Law.Prazos.calendario`). The five-year retentions do not move.
* The 15 days of arts. 156 n.º 3, 172 n.º 7 and 173-C n.º 5 are two weeks (CC art. 279 d));
  counted to the letter, they end one day later, before any move of the end
  (`transmissionOnTimeToTheLetter` for art. 156 n.º 3). Those of art. 171 n.º 1 c), «a contar do
  dia seguinte», are counted to the letter; read as two weeks, they would end one day earlier.
* Art. 159 n.os 7 and 8: the `notified` of `validationDeadline` is the day on which the electronic
  notification is deemed made. N.º 8 applies CPA arts. 112 and 113 to it; their rules on that day
  are not modelled.
* Art. 198 n.º 4 asks for invoices with «os elementos referidos no n.º 4 do artigo 100.º». In the
  republication (DL 20/2013 [anexo2] art. 100) that n.º 4 lists what the registers contain («Os
  registos a que se refere a alínea e) do n.º 1 contêm, pelo menos, as seguintes indicações»). In
  the consolidated text (vigor 2019-08-17) n.º 4 is about the contracts («Os contratos referidos na
  alínea d) do n.º 1 contêm todos os elementos essenciais à certificação») and that list is in a
  n.º 5. An observation, not a finding: the elements meant are clear and no definition depends on
  them.
* Art. 196 n.º 2 suspends the periods of INFARMED in the authorisation procedures while the
  applicant is asked for further elements. None of the dates here is one of a procedure to
  authorise a medicine; whether it reaches the 60 days of art. 175-E (approval of a protocol) is
  left open.
* "Imediatamente" (156 n.º 3) is read as the same day as receipt.
* The statute does not say from when the 10 days of 164 n.º 4 run; the trigger date (first publication or diffusion of
  the piece) is a parameter and that is a reading.
* 171 n.º 1 c) and d): the 15-day period applies to serious reactions in the Union and in third countries; the
  90-day period only to non-serious reactions occurring in the Union.  A non-serious reaction in a third country has
  no Eudravigilance deadline in this article.  Reactions found in the monitored literature are exempt (n.º 3 a)).
* 175-C n.º 4 ("estritamente necessário") is modelled as a cap by two parameters: compensation for time spent and
  expenses incurred; both are amounts the statute leaves to judgment.
* 178 n.º 7: "dolo ou negligência grosseira" is a fact about the party who received the recalled medicine.
* 175-E: the article has no deemed approval; silence of INFARMED after 60 days does not allow the study to start.
* 142 n.º 2 m) and 4 b): completeness requires 30 years of use in total; the 15 Member-State years are not a condition of
  completeness because n.º 4 b) provides for referral to the Committee when use in a Member State is below 15 years
  (`longUseProven` states the strict n.º 2 m) proof).  n.º 3 adds no input: marketing without a specific authorisation
  or reduced substances do not affect the proof.  For Community-list substances art. 144 n.º 3
  waives j), l), m) and switches off the refusal grounds of art. 143 n.º 1 d) and e)
  (`fundamentoAplicavel`).
* 171 n.º 2: clinical-trial reactions are outside the holder's Eudravigilance duty here (Lei 46/2004).
* Boundary-only theorems are kept; restatements of definitions were removed.
* Facts such as "a publicidade é proibida", "o risco é grave" are Boolean inputs.

## Findings
None.

## Left out
Art. 181-C (criteria for fixing the coima, all open-textured) is in the triage file.  Organisational parts of 164 n.º 1,
2, 5, 170-B n.º 4, 172 n.os 1 to 3, 5, 6, 9, 173-C n.º 1, 175-C n.os 2, 5, 7, 178 n.os 1 to 3, 198 n.os 1 to 3,
202 n.os 1 to 6, 9, 10, and the lists of content that are only checked as "present or not" in 142 and 159 n.º 3.
-/

namespace Law.Acts.DL_176_2006.P002

open Law Law.Saude.Medicamento
open Law.Prazos (fimDoPrazo passaFim)

/-! ## Helpers -/

/-- Last day of a period of `n` days for an act, counted from `trigger`: an end on a Sunday or a
holiday moves to the first working day.

Source: DL 176/2006 [decreto] art. 196 n.º 1 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def actEnd (trigger : Date) (n : Nat) : Date := fimDoPrazo trigger n

/-! ## Art. 142 and 144: traditional-use registration -/

/-- Elements of the application for traditional-use registration (art. 142 n.os 1 and 2); each field says the item is
supplied. -/
structure Application where
  /-- n.º 1 a): name/firm and address of the applicant. -/
  identification : Bool
  /-- n.º 1 b): tax/RNPC number supplied. -/
  taxNumber : Bool
  /-- n.º 1 b): the applicant has its seat, domicile or main establishment in another Member State. -/
  seatInOtherMemberState : Bool
  /-- n.º 1 c): a name is applicable to the medicine. -/
  nameApplicable : Bool
  /-- n.º 1 c): a name is proposed. -/
  nameProposed : Bool
  /-- n.º 1 d): pharmaceutical form and composition. -/
  formAndComposition : Bool
  /-- n.º 1 e): therapeutic indications. -/
  indications : Bool
  /-- n.º 2 a) to b), d) to f), h), i), n): the plain documents (contra-indications, dosage, preventive measures,
  SmPC draft, packaging reproductions, control methods, pharmaceutical tests, bibliographic safety review). -/
  plainDocuments : Bool
  /-- n.º 2 c): pharmacovigilance system description with proof. -/
  pharmacovigilance : Bool
  /-- n.º 2 g): manufacturing data supplied. -/
  manufacturingData : Bool
  /-- n.º 2 g): the medicine is manufactured in Portugal. -/
  manufacturedInPortugal : Bool
  /-- n.º 2 g): certificate of manufacturing authorisation in the manufacturer's country. -/
  manufacturingCertificate : Bool
  /-- n.º 2 j): the medicine is one of the plant combinations described there. -/
  isCombination : Bool
  /-- n.º 2 j): the data on the combination (and, if needed, on each substance) are supplied. -/
  combinationData : Bool
  /-- n.º 2 l): there is an authorisation, registration or refusal obtained in another State. -/
  foreignDecisionExists : Bool
  /-- n.º 2 l): those obtained abroad are supplied. -/
  foreignAuthorisations : Bool
  /-- n.º 2 m): years of therapeutic use proven by the bibliographic data or expert opinions. -/
  yearsOfUse : Nat
  /-- n.º 2 m): of those years, how many in a Member State. -/
  yearsInMemberState : Nat

/-- Items of art. 142 n.º 2 that art. 144 n.º 3 waives. -/
inductive WaivableItem
  | art142_2_j | art142_2_l | art142_2_m
  deriving DecidableEq, Repr

/-- Source: DL 176/2006 [decreto] art. 144 n.º 3 (vigor 1900-01-01). For an application concerning
a substance, preparation or combination on the Community list, items j), l), m) of art. 142 n.º 2
do not apply. -/
def itemRequired (onCommunityList : Bool) (_ : WaivableItem) : Bool := !onCommunityList

/-- The refusal grounds of art. 143 n.º 1 that art. 144 n.º 3 switches off. -/
inductive FundamentoIndeferimento
  /-- d): «O medicamento pode ser nocivo em condições normais de utilização». -/
  | nocivo
  /-- e): «Os dados relativos à utilização tradicional são insuficientes». -/
  | dadosInsuficientes
  deriving DecidableEq, Repr

/-- Source: DL 176/2006 [decreto] art. 144 n.º 3 (vigor 1900-01-01). Whether the ground of d) or
e) of art. 143 n.º 1 applies: not for a substance, preparation or combination on the Community
list. -/
def fundamentoAplicavel (onCommunityList : Bool) (_ : FundamentoIndeferimento) : Bool :=
  !onCommunityList

example : fundamentoAplicavel true .nocivo = false ∧
    fundamentoAplicavel true .dadosInsuficientes = false ∧
    fundamentoAplicavel false .nocivo = true := by
  decide

/-- Source: DL 176/2006 [decreto] art. 142 n.os 1 and 2 (vigor 1900-01-01). The application contains every element required by n.º 1 a) to e) (b) except for applicants seated in another Member State, c) only if a name is applicable) and the documents of n.º 2 (g) manufacturing certificate unless made in Portugal; j) only for combinations; j), l), m) not required when the application concerns a substance, preparation or combination on the Community list, art. 144 n.º 3; m) thirty years of use in total, the fifteen Member-State years being checked by art. 142 n.º 4 b)). -/
def applicationComplete (onCommunityList : Bool) (a : Application) : Prop :=
  a.identification = true ∧
  (a.taxNumber = true ∨ a.seatInOtherMemberState = true) ∧
  (a.nameApplicable = false ∨ a.nameProposed = true) ∧
  a.formAndComposition = true ∧ a.indications = true ∧
  a.plainDocuments = true ∧ a.pharmacovigilance = true ∧
  a.manufacturingData = true ∧
  (a.manufacturedInPortugal = true ∨ a.manufacturingCertificate = true) ∧
  (itemRequired onCommunityList .art142_2_j = false ∨ a.isCombination = false ∨ a.combinationData = true) ∧
  (itemRequired onCommunityList .art142_2_l = false ∨ a.foreignDecisionExists = false ∨
    a.foreignAuthorisations = true) ∧
  (itemRequired onCommunityList .art142_2_m = false ∨
    (30 ≤ a.yearsOfUse ∧ a.yearsInMemberState ≤ a.yearsOfUse))

/-- With no authorisation or refusal in another State there is nothing to supply under l). -/
example : applicationComplete false
    { identification := true, taxNumber := true, seatInOtherMemberState := false,
      nameApplicable := false, nameProposed := false, formAndComposition := true,
      indications := true, plainDocuments := true, pharmacovigilance := true,
      manufacturingData := true, manufacturedInPortugal := true,
      manufacturingCertificate := false, isCombination := false, combinationData := false,
      foreignDecisionExists := false, foreignAuthorisations := false, yearsOfUse := 30,
      yearsInMemberState := 15 } := by
  unfold applicationComplete
  decide

/-- Source: DL 176/2006 [decreto] art. 142 n.os 2 m) and 3 (vigor 1900-01-01). The proof of therapeutic use: at least thirty years before, of which fifteen mandatorily in a Member State; per n.º 3 it is irrelevant whether the product was marketed under a specific authorisation or whether its substances were reduced, so neither is an input. -/
def longUseProven (a : Application) : Prop :=
  30 ≤ a.yearsOfUse ∧ 15 ≤ a.yearsInMemberState ∧ a.yearsInMemberState ≤ a.yearsOfUse

instance (a : Application) : Decidable (longUseProven a) := by
  unfold longUseProven; infer_instance

/-- Source: DL 176/2006 [decreto] art. 142 n.º 4 b) (vigor 1900-01-01). INFARMED must send the application to the Committee when the medicine has been used for less than 15 years in a Member State. -/
def committeeReferralRequired (yearsInMemberState : Nat) : Prop := yearsInMemberState < 15

instance (n : Nat) : Decidable (committeeReferralRequired n) := by
  unfold committeeReferralRequired; infer_instance

/-- Source: DL 176/2006 [decreto] art. 144 n.º 1 (vigor 1900-01-01). The procedures of sections II and III of chapter II apply by analogy when a Community monograph exists, or the herbal medicine consists of substances, preparations or combinations on the Community list. -/
def analogousProcedure (monographExists onCommunityList : Bool) : Prop :=
  monographExists = true ∨ onCommunityList = true

/-- Source: DL 176/2006 [decreto] art. 144 n.º 4 (vigor 1900-01-01). Last day to submit the data of art. 142 n.º 2 j) to n): three months from the withdrawal of the substance from the Community list. -/
def resubmissionDeadline (withdrawal : Date) : Date := passaFim (addMonths withdrawal 3)

/-- Source: DL 176/2006 [decreto] art. 144 n.º 4 (vigor 1900-01-01). The registration is revoked when, on `today`, the deadline has passed without the data having been submitted by then. -/
def registrationRevoked (withdrawal today : Date) (submitted : Option Date) : Prop :=
  resubmissionDeadline withdrawal < today ∧
  match submitted with
  | none => True
  | some s => resubmissionDeadline withdrawal < s

instance (w t : Date) (s : Option Date) : Decidable (registrationRevoked w t s) := by
  unfold registrationRevoked
  cases s <;> simp <;> infer_instance

/-- Submitting on the last day of the period saves the registration. -/
theorem submit_on_deadline_not_revoked (w t : Date) :
    ¬ registrationRevoked w t (some (resubmissionDeadline w)) := by
  intro ⟨_, h⟩
  have : (resubmissionDeadline w).key < (resubmissionDeadline w).key := h
  omega

/-! ## Art. 156: duties of the marketing-authorisation holder and of promoting companies -/

/-- Source: DL 176/2006 [decreto] art. 156 n.º 2 b) (vigor 1900-01-01). Last day of the minimum period (five years from the date of first diffusion) during which advertising records must be kept available. -/
def adRecordsMinimumUntil (firstDiffusion : Date) : Date := addMonths firstDiffusion 60

/-- Source: DL 176/2006 [decreto] art. 156 n.º 2 b) (vigor 1900-01-01). Records are kept long enough when kept at least to the end of the five-year period. -/
def adRecordsKeptLongEnough (firstDiffusion keptUntil : Date) : Prop :=
  adRecordsMinimumUntil firstDiffusion ≤ keptUntil

instance (a b : Date) : Decidable (adRecordsKeptLongEnough a b) := by
  unfold adRecordsKeptLongEnough; infer_instance

/-- Source: DL 176/2006 [decreto] art. 156 n.º 3 (vigor 1900-01-01). A promoting company passes
the information on to the holder immediately (the day of receipt, reading) for adverse reactions,
and otherwise within fifteen days, read as two weeks.

Source: DL 176/2006 [decreto] art. 196 n.º 1 (vigor 1900-01-01). -/
def transmissionOnTime (adverseReaction : Bool) (received transmitted : Date) : Prop :=
  if adverseReaction then transmitted ≤ received else transmitted ≤ actEnd received 15

instance (b : Bool) (r t : Date) : Decidable (transmissionOnTime b r t) := by
  unfold transmissionOnTime; infer_instance

/-- Source: DL 176/2006 [decreto] art. 156 n.º 3 (vigor 1900-01-01). The other reading of the
«quinze dias»: fifteen days counted one by one, the end passed from a Sunday or holiday. -/
def transmissionOnTimeToTheLetter (adverseReaction : Bool) (received transmitted : Date) : Prop :=
  if adverseReaction then transmitted ≤ received
  else transmitted ≤ passaFim (received.addDays 15)

instance (b : Bool) (r t : Date) : Decidable (transmissionOnTimeToTheLetter b r t) := by
  unfold transmissionOnTimeToTheLetter; infer_instance

/-- Received on Saturday, 28 February 2026: two weeks end on Saturday, 14 March; fifteen days to
the letter end on Sunday the 15th and pass to Monday the 16th. -/
example : transmissionOnTime false ⟨2026, 2, 28⟩ ⟨2026, 3, 14⟩ ∧
    ¬ transmissionOnTime false ⟨2026, 2, 28⟩ ⟨2026, 3, 16⟩ ∧
    transmissionOnTimeToTheLetter false ⟨2026, 2, 28⟩ ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Received on Sunday, 20 September 2026: the two weeks end on Sunday, 4 October, and pass over
the holiday of the 5th to Tuesday the 6th. -/
example : transmissionOnTime false ⟨2026, 9, 20⟩ ⟨2026, 10, 6⟩ ∧
    ¬ transmissionOnTime false ⟨2026, 9, 20⟩ ⟨2026, 10, 7⟩ ∧
    ¬ transmissionOnTime true ⟨2026, 9, 20⟩ ⟨2026, 9, 21⟩ := by
  decide +kernel

/-- Source: DL 176/2006 [decreto] art. 156 n.os 4 and 5 (vigor 1900-01-01). The holder and the promoting company are jointly and severally liable for recruitment, training and acts of the medical sales representatives who have a contract; the liability does not depend on fault (the `atFault` input is ignored). -/
def jointlyLiable (hasContract : Bool) (_atFault : Bool) : Prop := hasContract = true

/-! ## Art. 159: transparency of sponsorship and benefits -/

/-- Source: DL 176/2006 [decreto] art. 159 n.º 4 (vigor 2017-02-05). Last day of the minimum five-year retention of the documentation of an event, counted from its conclusion. -/
def eventDocsMinimumUntil (conclusion : Date) : Date := addMonths conclusion 60

/-- Source: DL 176/2006 [decreto] art. 159 n.º 5 (vigor 2017-02-05). A benefit granted must be communicated on INFARMED's website within 30 days from the benefit taking effect. -/
def benefitCommunicationDeadline (effected : Date) : Date := actEnd effected 30

/-- Source: DL 176/2006 [decreto] art. 159 n.º 5 (vigor 2017-02-05). The communication is on time when made by the deadline. -/
def benefitCommunicatedOnTime (effected communicated : Date) : Prop :=
  communicated ≤ benefitCommunicationDeadline effected

instance (a b : Date) : Decidable (benefitCommunicatedOnTime a b) := by
  unfold benefitCommunicatedOnTime; infer_instance

/-- Source: DL 176/2006 [decreto] art. 159 n.º 7 (vigor 2017-02-05). Last day for the beneficiary to validate, or to explain its non-validation of, the benefit: 30 days after INFARMED's notification. -/
def validationDeadline (notified : Date) : Date := actEnd notified 30

/-- Outcome of a benefit entry after the beneficiary's reaction (n.os 6 to 8). -/
inductive BenefitStatus
  | validated | notValidatedWithReasons | tacitlyValid | pending
  deriving DecidableEq, Repr

/-- State of the entry when `fim` is the last day to react. A reaction dated after `today` does
not exist yet. -/
def benefitStatusAt (fim today : Date) (reaction : Option (Date × Bool)) : BenefitStatus :=
  match reaction.filter fun r => decide (r.1 ≤ today) with
  | some (d, v) =>
      if d ≤ fim then (if v then .validated else .notValidatedWithReasons) else .tacitlyValid
  | none => if today ≤ fim then .pending else .tacitlyValid

/-- Source: DL 176/2006 [decreto] art. 159 n.os 6, 7 and 8 (vigor 2017-02-05). The register entry
on `today`: a reaction made by the 30th day stands; without one it is pending until then and
tacitly valid after. `reaction` is its date and kind (`true` = validation). -/
def benefitStatus (notified today : Date) (reaction : Option (Date × Bool)) : BenefitStatus :=
  benefitStatusAt (validationDeadline notified) today reaction

theorem last_day_reaction_not_tacit (fim t : Date) (v : Bool) :
    benefitStatusAt fim t (some (fim, v)) ≠ .tacitlyValid := by
  unfold benefitStatusAt
  by_cases h : fim ≤ t
  · have hf : fim ≤ fim := Nat.le_refl _
    cases v <;> simp [Option.filter, h, hf]
  · have ht : t ≤ fim := Nat.le_of_lt (Nat.lt_of_not_le h)
    simp [Option.filter, h, ht]

/-- A reaction on the last day is in time. -/
theorem reaction_on_last_day_counts (n t : Date) (v : Bool) :
    benefitStatus n t (some (validationDeadline n, v)) ≠ .tacitlyValid :=
  last_day_reaction_not_tacit _ t v

/-- Notified on 1 May 2026, seen on the 5th: a reaction dated 20 May or 10 June is not there yet. -/
example :
    benefitStatus ⟨2026, 5, 1⟩ ⟨2026, 5, 5⟩ (some (⟨2026, 5, 20⟩, true)) = .pending ∧
    benefitStatus ⟨2026, 5, 1⟩ ⟨2026, 5, 5⟩ (some (⟨2026, 6, 10⟩, true)) = .pending ∧
    benefitStatus ⟨2026, 5, 1⟩ ⟨2026, 5, 20⟩ (some (⟨2026, 5, 20⟩, true)) = .validated := by
  decide +kernel

/-- Source: DL 176/2006 [decreto] art. 159 n.º 9 (vigor 2017-02-05). A benefit transferred directly to entities taking part in the scientific or promotional action is deemed granted to the organising entity. -/
def benefitRecipient (transferredDirectlyToParticipant : Bool) (participant organiser : α) : α :=
  if transferredDirectlyToParticipant then organiser else participant

/-- Source: DL 176/2006 [decreto] art. 159 n.os 12 and 13 (vigor 2017-02-05). The duty to communicate covers any advantage valued in money, except regular periodic remuneration of subordinate work and remuneration for non-subordinate work where the provider depends economically on the beneficiary of the activity. -/
def mustCommunicateBenefit (valuableInMoney regularSubordinatePay dependentContractorPay : Bool) : Prop :=
  valuableInMoney = true ∧ regularSubordinatePay = false ∧ dependentContractorPay = false

instance (a b c : Bool) : Decidable (mustCommunicateBenefit a b c) := by
  unfold mustCommunicateBenefit; infer_instance

/-- Source: DL 176/2006 [decreto] art. 159 n.º 1 (vigor 2017-02-05). A sponsored event satisfies the transparency rule when the sponsorship is stated in the promotional documents, the participants' documents and the published works, and INFARMED was told beforehand. -/
def sponsorshipCompliant (inPromotionalDocs inParticipantDocs inPublishedWorks priorNoticeToInfarmed : Bool) : Prop :=
  inPromotionalDocs = true ∧ inParticipantDocs = true ∧ inPublishedWorks = true ∧ priorNoticeToInfarmed = true

instance (a b c d : Bool) : Decidable (sponsorshipCompliant a b c d) := by
  unfold sponsorshipCompliant; infer_instance

/-! ## Art. 164: supervision of advertising -/

/-- Source: DL 176/2006 [decreto] art. 164 n.º 3 (vigor 1900-01-01). Publishing or disseminating prohibited advertising is the crime of desobediência (CP art. 348.º); administrative-offence liability is not excluded. -/
def isCrimeOfDisobedience (prohibitedAdvertising published : Bool) : Prop :=
  prohibitedAdvertising = true ∧ published = true

instance (a b : Bool) : Decidable (isCrimeOfDisobedience a b) := by
  unfold isCrimeOfDisobedience; infer_instance

/-- Source: DL 176/2006 [decreto] art. 164 n.º 4 (vigor 1900-01-01). Holders of authorisations or registrations (and the entities of art. 182 n.º 1) must send INFARMED a specimen of each advertising piece within 10 days; the starting date is not stated, here the first diffusion of the piece (reading). -/
def specimenOnTime (firstDiffusion sent : Date) : Prop := sent ≤ actEnd firstDiffusion 10

instance (a b : Date) : Decidable (specimenOnTime a b) := by
  unfold specimenOnTime; infer_instance

/-! ## Art. 170-B: public information on pharmacovigilance -/

/-- Source: DL 176/2006 [decreto] art. 170-B n.º 1 (vigor 2013-02-15). The holder must warn INFARMED, the Agency and the Commission before, or at the same time as, publishing pharmacovigilance information to the public. -/
def holderNoticeTimely (announcement infarmed agency commission : Date) : Prop :=
  infarmed ≤ announcement ∧ agency ≤ announcement ∧ commission ≤ announcement

instance (a b c d : Date) : Decidable (holderNoticeTimely a b c d) := by
  unfold holderNoticeTimely; infer_instance

/-- Source: DL 176/2006 [decreto] art. 170-B n.º 3 (vigor 2013-02-15). INFARMED must inform the other Member States, the Agency and the Commission at least 24 hours before publicly releasing pharmacovigilance information, unless protecting public health requires urgent public information. -/
def infarmedAdvanceNoticeOk (urgentPublicHealth : Bool) (hoursBefore : Nat) : Prop :=
  urgentPublicHealth = true ∨ 24 ≤ hoursBefore

instance (u : Bool) (h : Nat) : Decidable (infarmedAdvanceNoticeOk u h) := by
  unfold infarmedAdvanceNoticeOk; infer_instance

/-- Source: DL 176/2006 [decreto] art. 170-B n.º 5 (vigor 2013-02-15). Confidential personal or commercial information must be removed from the communiqués, unless public disclosure is necessary to protect public health. -/
def mustRemoveFromCommunique (confidentialPersonalOrCommercial necessaryForPublicHealth : Bool) : Prop :=
  confidentialPersonalOrCommercial = true ∧ necessaryForPublicHealth = false

instance (a b : Bool) : Decidable (mustRemoveFromCommunique a b) := by
  unfold mustRemoveFromCommunique; infer_instance

/-! ## Art. 171 and 172: reporting of suspected adverse reactions -/

/-- Where and how serious a suspected adverse reaction is. -/
structure Reaction where
  serious : Bool
  /-- occurred in the Union (otherwise in a third country). -/
  inUnion : Bool
  deriving DecidableEq, Repr

/-- Source: DL 176/2006 [decreto] art. 171 n.º 1 c) and d) (vigor 2013-02-15). Number of days (counted from the day after the holder became aware) within which the holder must report to Eudravigilance: 15 for serious reactions in the Union or in third countries, 90 for non-serious reactions in the Union, none for non-serious reactions in third countries. -/
def holderEudraDays (r : Reaction) : Option Nat :=
  if r.serious then some 15 else if r.inUnion then some 90 else none

/-- Source: DL 176/2006 [decreto] art. 171 n.os 2 and 3 (vigor 2013-02-15). Reactions in clinical trials are reported under Lei 46/2004 instead (n.º 2). For substances in the Agency's monitored literature the holder need not notify Eudravigilance of reactions included in the inventoried literature (but must follow the remaining literature). -/
def holderMustNotifyEudra (r : Reaction) (inClinicalTrial inInventoriedLiterature : Bool) : Prop :=
  inClinicalTrial = false ∧ inInventoriedLiterature = false ∧ (holderEudraDays r).isSome = true

instance (r : Reaction) (a b : Bool) : Decidable (holderMustNotifyEudra r a b) := by
  unfold holderMustNotifyEudra; infer_instance

/-- Source: DL 176/2006 [decreto] art. 171 n.º 1 c), d) (vigor 2013-02-15). Last day for the holder's Eudravigilance report, when one is due. -/
def holderEudraDeadline (r : Reaction) (aware : Date) : Option Date :=
  (holderEudraDays r).map fun n => passaFim (aware.addDays n)

/-- A non-serious reaction in a third country has no deadline and so no Eudravigilance duty under n.º 1 d). -/
theorem nonserious_third_country_no_duty (aware : Date) :
    holderEudraDeadline ⟨false, false⟩ aware = none := by
  simp [holderEudraDeadline, holderEudraDays]

/-- Source: DL 176/2006 [decreto] art. 172 n.º 7 (vigor 2013-02-15). Days from receipt within which INFARMED must forward to Eudravigilance a reaction notified in Portugal: 15 if serious, 90 if not. -/
def infarmedForwardDays (serious : Bool) : Nat := if serious then 15 else 90

/-- Source: DL 176/2006 [decreto] art. 172 n.º 7 (vigor 2013-02-15). Last day for INFARMED to forward the notification. -/
def infarmedForwardDeadline (serious : Bool) (received : Date) : Date :=
  actEnd received (infarmedForwardDays serious)

/-- Source: DL 176/2006 [decreto] art. 172 n.º 4 (vigor 2013-02-15). A notification concerning a biological medicine must include the medicine's name and batch number. -/
def biologicalNotificationComplete (isBiological nameGiven batchGiven : Bool) : Prop :=
  isBiological = false ∨ (nameGiven = true ∧ batchGiven = true)

instance (a b c : Bool) : Decidable (biologicalNotificationComplete a b c) := by
  unfold biologicalNotificationComplete; infer_instance

/-- INFARMED and the holder have the same number of days for reactions in the Union. The last day
can differ, because only the 15 days of INFARMED are read as two weeks (see the header). -/
theorem same_periods_in_union (serious : Bool) :
    holderEudraDays ⟨serious, true⟩ = some (infarmedForwardDays serious) := by
  cases serious <;> simp [holderEudraDays, infarmedForwardDays]

/-! ## Art. 173-C: single assessment of periodic safety reports -/

/-- Source: DL 176/2006 [decreto] art. 173-C n.º 2 (vigor 2013-02-15). INFARMED performs the single assessment when the Coordination Group designates it and none of the authorisations was granted by the centralised procedure. -/
def infarmedDoesSingleAssessment (designated anyCentralised : Bool) : Prop :=
  designated = true ∧ anyCentralised = false

instance (a b : Bool) : Decidable (infarmedDoesSingleAssessment a b) := by
  unfold infarmedDoesSingleAssessment; infer_instance

/-- Source: DL 176/2006 [decreto] art. 173-C n.º 3 (vigor 2013-02-15). Last day for the designated INFARMED to produce the assessment report: 60 days from receipt of the PSUR. -/
def assessmentReportDeadline (psurReceived : Date) : Date := actEnd psurReceived 60

/-- Source: DL 176/2006 [decreto] art. 173-C n.º 4 (vigor 2013-02-15). Last day for observations by INFARMED (if not designated) and by the holder: 30 days from receipt of the assessment report. -/
def observationsDeadline (reportReceived : Date) : Date := actEnd reportReceived 30

/-- Source: DL 176/2006 [decreto] art. 173-C n.º 5 (vigor 2013-02-15). Last day for the designated INFARMED to update the report: 15 days after the observations were received, then it goes to the PRAC. -/
def updateDeadline (observationsReceived : Date) : Date := actEnd observationsReceived 15

/-! ## Art. 175-C and 175-E: non-interventional post-authorisation safety studies -/

/-- Source: DL 176/2006 [decreto] art. 175-C n.º 1 (vigor 2013-02-15). The section applies to non-interventional post-authorisation safety studies carried out in Portugal, started, managed or financed by the holder (on its own initiative or by imposed obligation) that collect safety data from patients or health professionals. -/
def sectionApplies (inPortugal nonInterventional postAuthorisationSafety byHolder collectsPatientData : Bool) : Prop :=
  inPortugal = true ∧ nonInterventional = true ∧ postAuthorisationSafety = true ∧ byHolder = true ∧
  collectsPatientData = true

instance (a b c d e : Bool) : Decidable (sectionApplies a b c d e) := by
  unfold sectionApplies; infer_instance

/-- Source: DL 176/2006 [decreto] art. 175-C n.º 3 (vigor 2013-02-15). Studies whose performance promotes the use of the medicine are prohibited. -/
def studyAllowedByPromotion (promotesUse : Bool) : Prop := promotesUse = false

/-- Source: DL 176/2006 [decreto] art. 175-C n.º 4 (vigor 2013-02-15). Payment to a health professional may not exceed compensation of the time spent plus the expenses incurred (cents). -/
def paymentPermitted (payment timeCompensation expenses : Cents) : Prop :=
  payment ≤ timeCompensation + expenses

instance (a b c : Cents) : Decidable (paymentPermitted a b c) := by
  unfold paymentPermitted; infer_instance

/-- Source: DL 176/2006 [decreto] art. 175-C n.º 6 (vigor 2013-02-15). Last day to send the final report: twelve months after the end of data collection. -/
def finalReportDeadline (endOfDataCollection : Date) : Date :=
  passaFim (addMonths endOfDataCollection 12)

/-- Source: DL 176/2006 [decreto] art. 175-E n.º 2 (vigor 2013-02-15). Last day for INFARMED to decide on the draft protocol: 60 days from its submission. -/
def protocolDecisionDeadline (submitted : Date) : Date := actEnd submitted 60

/-- 31 May 2026 is a Sunday: the periods that end on it run until Monday, 1 June. -/
example :
    benefitCommunicationDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ ∧
    benefitStatus ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ none = .pending ∧
    resubmissionDeadline ⟨2026, 2, 28⟩ = ⟨2026, 5, 28⟩ ∧
    resubmissionDeadline ⟨2026, 3, 31⟩ = ⟨2026, 6, 30⟩ ∧
    finalReportDeadline ⟨2025, 5, 31⟩ = ⟨2026, 6, 1⟩ ∧
    assessmentReportDeadline ⟨2026, 4, 1⟩ = ⟨2026, 6, 1⟩ ∧
    protocolDecisionDeadline ⟨2026, 4, 1⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- 1 December 2014 was not a holiday: the 30 days from 1 November end on it. -/
example : benefitCommunicationDeadline ⟨2014, 11, 1⟩ = ⟨2014, 12, 1⟩ := by decide +kernel

/-- Monday, 2 March 2026: the holder has until the 17th, 15 days counted from the 3rd; INFARMED,
which counts two weeks from the receipt, until the 16th. Known on the 7th, the 22nd is a Sunday. -/
example :
    holderEudraDeadline ⟨true, true⟩ ⟨2026, 3, 2⟩ = some ⟨2026, 3, 17⟩ ∧
    infarmedForwardDeadline true ⟨2026, 3, 2⟩ = ⟨2026, 3, 16⟩ ∧
    holderEudraDeadline ⟨true, true⟩ ⟨2026, 3, 7⟩ = some ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- Source: DL 176/2006 [decreto] art. 175-E n.º 2 b) (vigor 2013-02-15). INFARMED may reasonably oppose the study if it promotes use, the design cannot reach its aims, or it is a clinical trial subject to its own law. -/
def oppositionGrounds (promotesUse designUnfit isClinicalTrial : Bool) : Prop :=
  promotesUse = true ∨ designUnfit = true ∨ isClinicalTrial = true

instance (a b c : Bool) : Decidable (oppositionGrounds a b c) := by
  unfold oppositionGrounds; infer_instance

/-- Source: DL 176/2006 [decreto] art. 175-E n.º 3 (vigor 2013-02-15). The study may start only after INFARMED approved the protocol: `approval` is the date of approval, if any. Silence after the 60 days is not approval. -/
def studyMayStart (approval : Option Date) (start : Date) : Prop :=
  match approval with
  | none => False
  | some a => a ≤ start

instance (a : Option Date) (s : Date) : Decidable (studyMayStart a s) := by
  unfold studyMayStart; cases a <;> simp <;> infer_instance

/-! ## Art. 178: recall system -/

/-- Source: DL 176/2006 [decreto] art. 178 n.º 5 (vigor 2013-09-06). If INFARMED considers that a medicine posing a serious public-health risk (n.º 4) reached patients it must issue public emergency communiqués within 24 hours; the number of hours allowed, or `none` if no communiqué is required. -/
def emergencyCommuniqueHours (seriousRisk reachedPatients : Bool) : Option Nat :=
  if seriousRisk && reachedPatients then some 24 else none

/-- Source: DL 176/2006 [decreto] art. 178 n.º 4 (vigor 2013-09-06). Where INFARMED suspects a serious risk to public health from a medicine it must send the rapid alert without delay to the other Member States and to all those in the marketing chain in Portugal. -/
def mustSendRapidAlert (suspectsSeriousRisk : Bool) : Prop := suspectsSeriousRisk = true

/-- Who may be involved in a recall. -/
inductive Party
  | holder | distributor | pharmacy | otherLawfulHolder
  deriving DecidableEq, Repr

/-- Source: DL 176/2006 [decreto] art. 178 n.º 6 (vigor 2013-09-06). The holders are responsible for withdrawal, recall and disposal; the distributor, pharmacy or other lawful holder may trigger a withdrawal only for medicines whose shelf life has expired. -/
def mayTriggerWithdrawal (p : Party) (expired : Bool) : Prop :=
  p = .holder ∨ expired = true

instance (p : Party) (e : Bool) : Decidable (mayTriggerWithdrawal p e) := by
  unfold mayTriggerWithdrawal; infer_instance

/-- Source: DL 176/2006 [decreto] art. 178 n.º 7 (vigor 2013-09-06). Recalled medicines are credited to distributors, pharmacies, outlets and care units and the holders bear the financial consequences, except for wilful misconduct or gross negligence (of the party credited, reading). -/
def holderBearsCost (partyWilfulOrGrossNegligence : Bool) : Prop :=
  partyWilfulOrGrossNegligence = false

instance (b : Bool) : Decidable (holderBearsCost b) := by
  unfold holderBearsCost; infer_instance

/-! ## Art. 198 and 202 -/

/-- Source: DL 176/2006 [decreto] art. 198 n.º 4 (vigor 1900-01-01). Last day of the five years during which entities that market or dispense medicines must keep the purchase invoices, counted from the invoice date (reading: the start is not stated). -/
def invoiceRetentionUntil (invoiceDate : Date) : Date := addMonths invoiceDate 60

/-- Source: DL 176/2006 [decreto] art. 202 n.º 7 (vigor 2013-02-15). Until the recall regulation exists, the period for selling off recalled medicines is the one fixed in the recall decision or, if none was fixed, the shelf life of the medicine (in days); applies to the cases not covered by the 1988/1993 Despachos ("nos restantes casos"). -/
def sellOffPeriodDays (fixedByDecision : Option Nat) (shelfLifeDays : Nat) : Nat :=
  fixedByDecision.getD shelfLifeDays

/-- Source: DL 176/2006 [decreto] art. 202 n.º 8 (vigor 2013-02-15). Homeopathic medicines authorised or registered under the legislation in force on 31 December 1993 are not subject to the registration or authorisation duty of this decree-law (reading: authorised or registered on or before that date). -/
def homeopathicExempt (authorisedOrRegisteredBefore : Option Date) : Prop :=
  match authorisedOrRegisteredBefore with
  | none => False
  | some d => d ≤ ⟨1993, 12, 31⟩

instance (o : Option Date) : Decidable (homeopathicExempt o) := by
  unfold homeopathicExempt; cases o <;> simp <;> infer_instance

end Law.Acts.DL_176_2006.P002
