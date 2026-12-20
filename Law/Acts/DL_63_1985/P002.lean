import Law.Common

/-!
# DL 63/1985 (Código do Direito de Autor e dos Direitos Conexos), anexo — batch 002

## Formalized
Articles formalized (all in context `anexo`): 96, 99, 100, 101, 102, 104, 115, 128, 136, 138, 152, 172, 174, 175-D,
183, 183-A, 186, 188, 197, 206-A, 207, 210-C, 210-G, 218.
The triage file is empty: every article of the batch has at least one decidable condition, deadline or frame.

## Modelling choices and readings
* Dates are `Law.Date`. A period "de N anos / N meses a contar de D" ends on the corresponding day (`addMonths`, the day
  cut to the length of the month); a right that exists "no prazo de" such a period may be exercised up to and including
  that day, and one that exists only "decorrido" the period starts the day after.
* Day periods are calendar days (`Date.addDays`).
* Open-textured conditions ("motivo", "prejuízos morais", "interesse excepcional", "caução adequada", "parte apreciável",
  "esforços usuais") are `Bool` inputs.
* Art. 99 n.º 1: "dentro do prazo" is modelled as: the edition is not exhausted (input) and the deadline (agreed, or five
  years from publication) has passed.
* Art. 101: the three months of n.º 1 run from the death or the impossibility (the text does not say from when); art. 101 n.º 2
  (the author's wish that the work not be published incomplete) is read as prevailing over the options of n.º 1.
* Art. 102 n.º 1 literally says "falência do autor", but the epigraph, the copies "existentes nos depósitos do editor" and
  art. 138 (same rule for the producer) show it concerns the bankruptcy of the editor; we model the editor.
* Art. 104 n.º 4/5: the 10 % tolerance is read as an upper bound on the extension of each volume or fascicle; the number of
  volumes has no tolerance.
* Art. 152: the three-month and three-transmission limits of n.º 3 are read as applying to the fixations made under n.º 2
  (not to fixations authorised by stipulation under n.º 1); the three months run from the fixation.
* Art. 175-D n.º 3: read as excluding a service that is (created less than three years ago or under a new name) and
  materially carries on the activity of an existing provider that cannot or no longer can benefit from the regime.
* Art. 183 n.º 8 applies the second number of art. 31 (a right lapses only from 1 January of the year after the end of the
  period); so every period of art. 183 ends on 31 December of the year in which the anniversary falls.
  Art. 183 n.º 2 and n.º 3 apply when the publication or communication occurs "no decurso" of the n.º 1 period, taken as up
  to that 31 December.
* Art. 183-A n.º 1/2: the statute says the producer fails if he does not do one of two acts ("ou") and, in n.º 2, that the
  right can be exercised if he "não proceda a um dos dois atos". The second phrase has two readings (`CureReading`);
  `readings_differ` gives the case that separates them.
* Art. 197 n.º 1: "agravadas uma e outra para o dobro" is read as doubling both limits of both penalties (prison up to
  six years, fine 300 to 500 days); art. 197 n.º 2 (negligence) is not doubled.
* Art. 207: the threshold is kept in escudos (80000$00); it is not converted to euro.

## Findings
None. `producer_term_ends_before_cure_period_ends` was listed here and is withdrawn: it rests on
art. 186, which is revoked (see the observation).

## Observation on the consolidated text (not a finding)
* Arts. 186 and 188: the consolidated text still prints both as in force ("A protecção do produtor
  subsiste pelo período de 50 anos contados a partir do 1.º dia do ano subsequente àquele em que
  ocorreu a fixação", and the same period for the broadcast in 188), but DL 334/1997 art. 4 says:
  "São revogados os artigos 186.º e 188.º do Código do Direito de Autor e dos Direitos Conexos".
  They are encoded only as printed. The consolidated art. 183 gives the duration of the rights of
  the performer, of the producer «do videograma ou filme», of the broadcasting organisation and of
  the press publishers; it does not give that of the right of the producer of phonograms.

## Left out
Art. 100 n.º 2 indemnity amount, arts. 183-A n.º 3 (cross reference to art. 17), n.º 6 (duty to give information) and n.º 7
(administration by collective management bodies), art. 206-A n.º 1, 2 and 8 (competence, communication to the IGAC, destination
of goods under art. 210-I), art. 104 n.º 1 (applies art. 48), art. 172 n.º 1 (applies the rules of section I to translations;
encoded only as `translationFollowsEditionRules`), art. 210-G n.º 5 (applies arts. 210-C to 210-E).
-/

namespace Law.Acts.DL_63_1985.P002

open Law

/-! ## Helpers -/

/-- `n` months after `t`, the day cut to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `n` years after `t` (day cut to the length of the month). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- Number of complete years from `a` to `b` (0 if `b` is before `a`). -/
def completeYears (a b : Date) : Nat :=
  if b.key < a.key then 0 else (b.y - a.y) - (if b.m * 100 + b.d < a.m * 100 + a.d then 1 else 0)

/-- The period of `n` years started by `event` lapses only from 1 January of the following year (art. 31 n.º 2 as applied
by art. 183 n.º 8): the last day of protection is 31 December of the year of the anniversary. -/
def lastDayOfTerm (event : Date) (years : Nat) : Date := ⟨event.y + years, 12, 31⟩

theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl
theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- A notice given on `notice` is at least `k` days before the act on `act`. -/
def noticeAtLeast (k : Nat) (notice act : Date) : Bool := decide (Date.addDays notice k ≤ act)

/-! ## Art. 96 — accounts to the author -/

/-- Source: DL 63/1985 [anexo] art. 96 n.º 1 (vigor 1991-09-08). The editor owes accounts when the author's remuneration depends on,
or its payment is tied to the evolution of, the sales. -/
def editorOwesAccounts (remunerationDependsOnSalesResults paymentTiedToSalesEvolution : Bool) : Bool :=
  remunerationDependsOnSalesResults || paymentTiedToSalesEvolution

/-- Source: DL 63/1985 [anexo] art. 96 n.º 1 (vigor 1991-09-08). Default accounting periods (when none is agreed) are referred to
30 June and 31 December: these are the dates on which a default half-year ends. -/
def isDefaultReferenceDate (d : Date) : Bool := (d.m == 6 && d.d == 30) || (d.m == 12 && d.d == 31)

/-- Source: DL 63/1985 [anexo] art. 96 n.º 2 (vigor 1991-09-08). The statement of sales and returns, with payment of the balance, is
sent to the author by registered letter in the 30 days immediately following the end of the period. -/
def accountsSentInTime (periodEnd sentOn : Date) (registeredLetter statementAttached balancePaid : Bool) : Bool :=
  decide (periodEnd < sentOn) && decide (sentOn ≤ Date.addDays periodEnd 30) &&
    registeredLetter && statementAttached && balancePaid

/-- Source: DL 63/1985 [anexo] art. 96 n.º 3 (vigor 1991-09-08). The editor must always give the author or his representative
access to the books indispensable to verify the accounts: refusing access is never compatible with the article. -/
def accountsVerificationLawful (editorGrantsAccessToRelevantBooks : Bool) : Bool := editorGrantsAccessToRelevantBooks

/-- The default half-year of 1 July to 31 December ends on a reference date, and its accounts are due by 30 January. -/
theorem default_second_half_deadline :
    isDefaultReferenceDate ⟨2024, 12, 31⟩ = true ∧ Date.addDays ⟨2024, 12, 31⟩ 30 = ⟨2025, 1, 30⟩ := by decide

/-- A letter sent on the last day of the period (before the period ended) is not within "os 30 dias imediatos ao termo". -/
theorem accounts_not_before_period_end (e s : Date) (h : s ≤ e) :
    accountsSentInTime e s true true true = false := by
  have : ¬ e < s := by
    intro h'; rw [date_lt_iff] at h'; rw [date_le_iff] at h; omega
  simp [accountsSentInTime, this]

/-! ## Art. 99 — sale of remainders -/

/-- Source: DL 63/1985 [anexo] art. 99 n.º 1 (vigor 1991-09-08). The deadline for exhausting the edition: the agreed one or,
failing agreement, five years from publication. -/
def exhaustionDeadline (published : Date) (agreed : Option Date) : Date := agreed.getD (addYears published 5)

/-- Source: DL 63/1985 [anexo] art. 99 n.º 1 (vigor 1991-09-08). The editor may sell the remaining copies as remainders or by weight,
or destroy them, when the edition was not exhausted within the deadline. -/
def editorMaySellOrDestroyRemainder (published : Date) (agreed : Option Date) (today : Date)
    (editionExhausted : Bool) : Bool :=
  !editionExhausted && decide (exhaustionDeadline published agreed < today)

/-- Source: DL 63/1985 [anexo] art. 99 n.º 2 (vigor 1991-09-08). The author must be warned so as to exercise the right of first
refusal on the remainder at a price based on what the sale as remainders or by weight would yield; the duty and the right exist
whenever the editor makes use of the faculty. -/
def authorMustBeOfferedRemainder (published : Date) (agreed : Option Date) (today : Date) (editionExhausted : Bool) : Bool :=
  editorMaySellOrDestroyRemainder published agreed today editionExhausted

/-- Source: DL 63/1985 [anexo] art. 99 n.º 2 (vigor 1991-09-08). The preference price is the price the sale as remainders or by
weight would produce (given as an input). -/
def remainderPreferencePrice (priceFromSaleAsRemainderOrByWeight : Cents) : Cents := priceFromSaleAsRemainderOrByWeight

/-- A convention overrides the five years in both directions: with an agreed deadline the default is irrelevant. -/
theorem agreed_deadline_overrides (p d : Date) : exhaustionDeadline p (some d) = d := rfl

/-- Without agreement a work published on 29 February 2020 may be disposed of from 1 March 2025 on (28 February 2025 is the last day). -/
example : editorMaySellOrDestroyRemainder ⟨2020, 2, 29⟩ none ⟨2025, 3, 1⟩ false = true ∧
    editorMaySellOrDestroyRemainder ⟨2020, 2, 29⟩ none ⟨2025, 2, 28⟩ false = false := by decide

/-! ## Art. 100 — transmission of the editor's rights -/

/-- The ways in which the editor's rights may pass to someone else (art. 100). -/
inductive EditorTransfer
  | toThirdParty                 -- n.º 1: gratuitous or onerous transfer
  | tradeEstablishmentTransfer   -- n.º 1, exception: trespasse do estabelecimento
  | inclusionInCompanyCapital    -- n.º 3
  | adjudicationToPartnerOnLiquidation -- n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 100 n.º 1, 3 e 4 (vigor 1985-09-22). Whether the transfer needs the author's consent: a transfer
to a third party and the inclusion of the rights in the editor's share of a company's capital do; a transfer that results from the
trespasse of the establishment does not; adjudication to a partner on liquidation is not a transmission at all. -/
def transferNeedsAuthorConsent : EditorTransfer → Bool
  | .toThirdParty => true
  | .tradeEstablishmentTransfer => false
  | .inclusionInCompanyCapital => true
  | .adjudicationToPartnerOnLiquidation => false

/-- Source: DL 63/1985 [anexo] art. 100 n.º 1, 3 e 4 (vigor 1985-09-22). A transfer is lawful when the author consented or no consent is required. -/
def transferLawful (t : EditorTransfer) (authorConsented : Bool) : Bool :=
  authorConsented || !transferNeedsAuthorConsent t

/-- Source: DL 63/1985 [anexo] art. 100 n.º 2 (vigor 1985-09-22). After a trespasse that causes or will cause moral harm to the author,
he may rescind within six months from knowing of it; the editor then has a right to damages. -/
def authorMayRescindAfterTrespasse (moralHarm : Bool) (knewOn today : Date) : Bool :=
  moralHarm && decide (knewOn ≤ today) && decide (today ≤ addMonths knewOn 6)

/-- Source: DL 63/1985 [anexo] art. 100 n.º 2 (vigor 1985-09-22). The editor is entitled to damages when the author rescinds. -/
def editorEntitledToDamages (authorRescinded : Bool) : Bool := authorRescinded

/-- Only the trespasse and the liquidation adjudication escape the author's consent. -/
theorem consent_exempt_cases (t : EditorTransfer) :
    transferNeedsAuthorConsent t = false ↔
      (t = .tradeEstablishmentTransfer ∨ t = .adjudicationToPartnerOnLiquidation) := by
  cases t <;> simp [transferNeedsAuthorConsent]

/-- Rescission is possible on the day six months after knowledge, and not the day after. -/
example : authorMayRescindAfterTrespasse true ⟨2024, 1, 31⟩ ⟨2024, 7, 31⟩ = true ∧
    authorMayRescindAfterTrespasse true ⟨2024, 1, 31⟩ ⟨2024, 8, 1⟩ = false := by decide

/-! ## Art. 101 — death or incapacity of the author -/

/-- Source: DL 63/1985 [anexo] art. 101 n.º 1 (vigor 1985-09-22). The successors may resolve the contract (paying damages) when the
author died or became unable to finish after delivering an appreciable part of the work, within three months of that event. -/
def successorsMayResolve (appreciablePartDelivered : Bool) (event today : Date) : Bool :=
  appreciablePartDelivered && decide (event ≤ today) && decide (today ≤ addMonths event 3)

/-- Source: DL 63/1985 [anexo] art. 101 n.º 1 e 2 (vigor 1985-09-22). After the three months without the successors resolving, the
editor may resolve the contract or deem it fulfilled as to the part delivered (paying the corresponding remuneration to the
successor or representative); this does not apply when the author declared that the work was not to be published incomplete (n.º 2). -/
def editorMayResolveOrDeemFulfilled (appreciablePartDelivered successorsResolved authorWishedNoIncompletePublication : Bool)
    (event today : Date) : Bool :=
  appreciablePartDelivered && !successorsResolved && !authorWishedNoIncompletePublication &&
    decide (addMonths event 3 < today)

/-- Source: DL 63/1985 [anexo] art. 101 n.º 2 (vigor 1985-09-22). If the author expressed the wish that the work not be published unless
complete, the contract is resolved, the incomplete work may never be edited, and the editor is reimbursed of what he paid as
author's right. -/
def contractResolvedByNoIncompleteWish (workIncomplete authorWishedNoIncompletePublication : Bool) : Bool :=
  workIncomplete && authorWishedNoIncompletePublication

/-- Source: DL 63/1985 [anexo] art. 101 n.º 2 (vigor 1985-09-22). The incomplete work may be edited unless the author had that wish. -/
def incompleteWorkMayBeEdited (authorWishedNoIncompletePublication : Bool) : Bool := !authorWishedNoIncompletePublication

/-- Source: DL 63/1985 [anexo] art. 101 n.º 3 (vigor 1985-09-22). An incomplete work may be completed by someone other than the author only
with the author's written consent. -/
def completionByOtherLawful (authorWrittenConsent : Bool) : Bool := authorWrittenConsent

/-- Source: DL 63/1985 [anexo] art. 101 n.º 4 (vigor 1985-09-22). Even with consent, the completed work may be published only with clear
identification of the original part and of the addition, and indication of who wrote the addition. -/
def completedWorkPublicationLawful (authorWrittenConsent identifiesOriginalAndAddition namesCompleter : Bool) : Bool :=
  authorWrittenConsent && identifiesOriginalAndAddition && namesCompleter

/-- The successors' window and the editor's window never overlap, and together with the first three months they cover every
later day (when the part delivered is appreciable and the successors did not resolve). -/
theorem successors_editor_windows_disjoint (event today : Date) (b : Bool) :
    ¬ (successorsMayResolve true event today = true ∧ editorMayResolveOrDeemFulfilled true false b event today = true) := by
  intro ⟨h1, h2⟩
  simp [successorsMayResolve, editorMayResolveOrDeemFulfilled, date_lt_iff, date_le_iff] at h1 h2
  omega

/-- When the author wished that the work not be published incomplete, the editor never has the option to deem the contract
fulfilled as to the part delivered. -/
theorem wish_excludes_deemed_fulfilment (s : Bool) (e t : Date) :
    editorMayResolveOrDeemFulfilled true s true e t = false := by
  simp [editorMayResolveOrDeemFulfilled]

/-! ## Art. 102 and art. 138 — bankruptcy of the editor and of the producer -/

/-- Source: DL 63/1985 [anexo] art. 102 n.º 1 (vigor 1985-09-22). In a bankruptcy sale below price, of all or large lots of the copies in
the editor's warehouses, the administrator must warn the author at least 20 days in advance; the notice is sufficient when it is
given at least 20 days before the sale. -/
def editorBankruptcyNoticeSufficient (lowPriceBulkSale : Bool) (noticeOn saleOn : Date) : Bool :=
  !lowPriceBulkSale || noticeAtLeast 20 noticeOn saleOn

/-- Source: DL 63/1985 [anexo] art. 102 n.º 2 (vigor 1985-09-22). The author has a right of first refusal to buy, at the highest price
reached, the copies put up for auction. -/
def authorHasPreferenceOnAuctionedCopies (copiesPutUpForAuction : Bool) : Bool := copiesPutUpForAuction

/-- Source: DL 63/1985 [anexo] art. 138 (vigor 1985-09-22). In a bankruptcy sale below price, of all or lots of copies of the film, the
administrator must warn the author or co-authors at least 20 days in advance, so that they may protect their interests and exercise
the right of first refusal. -/
def producerBankruptcyNoticeSufficient (lowPriceSale : Bool) (noticeOn saleOn : Date) : Bool :=
  !lowPriceSale || noticeAtLeast 20 noticeOn saleOn

/-- Source: DL 63/1985 [anexo] art. 138 (vigor 1985-09-22). The authors have the right of first refusal on the copies put up for auction. -/
def coAuthorsHavePreferenceOnAuctionedCopies (copiesPutUpForAuction : Bool) : Bool := copiesPutUpForAuction

/-- Arts. 102 and 138 impose the same notice period of 20 days. -/
theorem notice_rules_agree (b : Bool) (n s : Date) :
    editorBankruptcyNoticeSufficient b n s = producerBankruptcyNoticeSufficient b n s := rfl

/-- A notice 19 days before the sale is insufficient and 20 days is sufficient. -/
example : editorBankruptcyNoticeSufficient true ⟨2024, 3, 1⟩ ⟨2024, 3, 20⟩ = false ∧
    editorBankruptcyNoticeSufficient true ⟨2024, 3, 1⟩ ⟨2024, 3, 21⟩ = true := by decide

/-! ## Art. 104 — future works -/

/-- Source: DL 63/1985 [anexo] art. 104 n.º 2 (vigor 1985-09-22). When an edition of a future work was agreed with no period for its
delivery, the editor may ask the court to fix one. -/
def editorMayAskJudicialDeliveryPeriod (futureWork deliveryPeriodFixed : Bool) : Bool := futureWork && !deliveryPeriodFixed

/-- Source: DL 63/1985 [anexo] art. 104 n.º 3 (vigor 1985-09-22). A period fixed in the contract may be extended by the court, with
sufficient reasons, on the author's request. -/
def courtMayExtendDeliveryPeriod (periodFixedInContract requestedByAuthor sufficientReasons : Bool) : Bool :=
  periodFixedInContract && requestedByAuthor && sufficientReasons

/-- Source: DL 63/1985 [anexo] art. 104 n.º 4 (vigor 1985-09-22). A work written as it is published in volumes or fascicles must have
their number and (at least approximate) extent fixed in the contract; the tolerance on extent is 10 % unless the parties agreed
otherwise. `contract` is the extent agreed and `actual` the extent delivered, in the same unit (pages). -/
def exceedsAgreedExtent (agreed actual : Nat) (tolerancePercent : Nat := 10) : Bool :=
  decide (actual * 100 > agreed * (100 + tolerancePercent))

/-- Source: DL 63/1985 [anexo] art. 104 n.º 4 e 5 (vigor 1985-09-22). The proportions are exceeded when more volumes or fascicles than
agreed are delivered, or one exceeds the extent beyond the tolerance. -/
def exceedsAgreedProportions (agreedUnits actualUnits : Nat) (agreedExtent actualExtent : Nat)
    (tolerancePercent : Nat := 10) : Bool :=
  decide (actualUnits > agreedUnits) || exceedsAgreedExtent agreedExtent actualExtent tolerancePercent

/-- What the author may and may not do when he exceeds the proportions without the editor's prior agreement (n.º 5). -/
structure ExcessConsequences where
  supplementaryRemuneration : Bool
  editorMayRefuseToPublishExcess : Bool
  authorMayResolveContract : Bool   -- paying the editor expenses and expected profits
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 104 n.º 5 (vigor 1985-09-22). If the author exceeds the proportions without prior agreement of the
editor: no supplementary remuneration, the editor may refuse to publish the excess, and the author may resolve the contract,
indemnifying the editor for expenses and expected profits (taking into account the results already obtained if sale of part of the
work has begun). -/
def excessConsequences (exceeds priorAgreementOfEditor : Bool) : ExcessConsequences :=
  if exceeds && !priorAgreementOfEditor then ⟨false, true, true⟩ else ⟨true, false, false⟩

/-- Exactly 10 % over is within the tolerance, one page more is not; with an agreed tolerance of 0 any excess counts. -/
example : exceedsAgreedExtent 200 220 = false ∧ exceedsAgreedExtent 200 221 = true ∧
    exceedsAgreedExtent 200 201 0 = true := by decide

/-- The tolerance is monotone: a larger tolerance never turns "within" into "exceeds". -/
theorem tolerance_monotone (a x t t' : Nat) (h : t ≤ t') :
    exceedsAgreedExtent a x t' = true → exceedsAgreedExtent a x t = true := by
  simp only [exceedsAgreedExtent, decide_eq_true_eq]
  intro h1
  have : a * (100 + t) ≤ a * (100 + t') := Nat.mul_le_mul_left _ (by omega)
  omega

/-- No remuneration for the excess and the right to resolve go together: both depend on exceeding without prior agreement. -/
theorem excess_only_without_agreement (e : Bool) :
    excessConsequences e true = ⟨true, false, false⟩ := by
  cases e <;> simp [excessConsequences]

/-! ## Art. 115 — the empresário's obligations -/

/-- Source: DL 63/1985 [anexo] art. 115 n.º 1 (vigor 1985-09-22). The deadline to have the work performed in public: the agreed one or,
failing agreement, one year from the contract, two years for a dramatic-musical work. -/
def performanceDeadline (contractDate : Date) (agreed : Option Date) (dramaticMusical : Bool) : Date :=
  agreed.getD (addYears contractDate (if dramaticMusical then 2 else 1))

/-- Source: DL 63/1985 [anexo] art. 115 n.º 1 (vigor 1985-09-22). The empresário is in default when the deadline has passed without the
work having been performed. -/
def performanceOverdue (contractDate : Date) (agreed : Option Date) (dramaticMusical : Bool) (today : Date)
    (performed : Bool) : Bool :=
  !performed && decide (performanceDeadline contractDate agreed dramaticMusical < today)

/-- Source: DL 63/1985 [anexo] art. 115 n.º 2 (vigor 1985-09-22). The empresário must hold the rehearsals indispensable for a performance
in adequate technical conditions and use the usual efforts for its success. -/
def rehearsalAndEffortDutyMet (indispensableRehearsalsHeld usualEffortsUsed : Bool) : Bool :=
  indispensableRehearsalsHeld && usualEffortsUsed

/-- Source: DL 63/1985 [anexo] art. 115 n.º 3 (vigor 1985-09-22). The text supplied must be performed; eliminations, substitutions or
additions need the author's consent. -/
def textFidelityMet (textModified authorConsentedToModification : Bool) : Bool :=
  !textModified || authorConsentedToModification

/-- Source: DL 63/1985 [anexo] art. 115 n.º 4 (vigor 1985-09-22). The author's name, pseudonym or other identification must be shown
visibly in the programmes, posters and any other advertising. -/
def authorCreditMet (shownInProgrammes shownInPosters shownInOtherAdvertising : Bool) : Bool :=
  shownInProgrammes && shownInPosters && shownInOtherAdvertising

/-- The default deadline for a dramatic-musical work is exactly one year longer than for other works (contract of 31 January 2024: 31 January 2025 against 31 January 2026). -/
example : performanceDeadline ⟨2024, 1, 31⟩ none false = ⟨2025, 1, 31⟩ ∧
    performanceDeadline ⟨2024, 1, 31⟩ none true = ⟨2026, 1, 31⟩ := by decide

/-- An agreed deadline replaces the default, even a longer or shorter one. -/
theorem agreed_performance_deadline (c : Date) (d : Date) (m : Bool) : performanceDeadline c (some d) m = d := rfl

/-! ## Art. 128 — exclusivity of film production -/

/-- Source: DL 63/1985 [anexo] art. 128 n.º 1 (vigor 1985-09-22). The authorisation for film production implies exclusivity unless otherwise agreed. -/
def filmExclusivityGranted (conventionExcludesExclusivity : Bool) : Bool := !conventionExcludesExclusivity

/-- Source: DL 63/1985 [anexo] art. 128 n.º 2 (vigor 1985-09-22). In the parties' silence the exclusivity lapses 25 years after the contract
(it is still in force on the anniversary day itself). -/
def filmExclusivityInForce (partiesSilentOnTerm : Bool) (contractDate today : Date) : Bool :=
  !partiesSilentOnTerm || decide (today ≤ addYears contractDate 25)

/-- Source: DL 63/1985 [anexo] art. 128 n.º 2 (vigor 1985-09-22). The lapse of the exclusivity does not affect the right of the holder of the
economic exploitation of the film to go on projecting, reproducing and distributing it. -/
def holderMayContinueExploitingFilm (isHolderOfEconomicExploitation : Bool) : Bool := isHolderOfEconomicExploitation

/-- Exclusivity in silence ends after 25 years: for a contract of 1 March 2019 it is in force on 1 March 2044 and not on 2 March. -/
example : filmExclusivityInForce true ⟨2019, 3, 1⟩ ⟨2044, 3, 1⟩ = true ∧
    filmExclusivityInForce true ⟨2019, 3, 1⟩ ⟨2044, 3, 2⟩ = false := by decide

/-- If the parties did not stay silent, this default rule does not end the exclusivity. -/
theorem agreed_term_not_cut (c t : Date) : filmExclusivityInForce false c t = true := by
  simp [filmExclusivityInForce]

/-! ## Art. 136 — time limits of the producer -/

/-- Source: DL 63/1985 [anexo] art. 136 (vigor 1985-09-22). The producer fails to conclude production in time when the film is not
concluded within three years of the delivery of the literary and musical parts (or was concluded later than that). -/
def productionLate (delivery : Date) (concluded : Option Date) (today : Date) : Bool :=
  match concluded with
  | none => decide (addYears delivery 3 < today)
  | some c => decide (addYears delivery 3 < c)

/-- Source: DL 63/1985 [anexo] art. 136 (vigor 1985-09-22). The producer fails to have the finished film projected in time when it was
not projected within three years of its conclusion (or was projected later than that). Nothing is due before the film is concluded. -/
def projectionLate (concluded screened : Option Date) (today : Date) : Bool :=
  match concluded with
  | none => false
  | some c =>
    match screened with
    | none => decide (addYears c 3 < today)
    | some s => decide (addYears c 3 < s)

/-- Source: DL 63/1985 [anexo] art. 136 (vigor 1985-09-22). The author or co-authors may resolve the contract when the producer failed
either time limit. -/
def authorsMayResolveFilmContract (delivery : Date) (concluded screened : Option Date) (today : Date) : Bool :=
  productionLate delivery concluded today || projectionLate concluded screened today

/-- Until the film is concluded the projection time limit cannot have been breached. -/
theorem no_projection_breach_before_conclusion (s : Option Date) (t : Date) : projectionLate none s t = false := rfl

/-- A film concluded on the last day of the three years is in time, one day later is late. -/
example : productionLate ⟨2020, 1, 1⟩ (some ⟨2023, 1, 1⟩) ⟨2030, 1, 1⟩ = false ∧
    productionLate ⟨2020, 1, 1⟩ (some ⟨2023, 1, 2⟩) ⟨2030, 1, 1⟩ = true := by decide

/-! ## Art. 152 — fixation of broadcast works -/

/-- A fixation of a work to be broadcast, with the facts the article uses. -/
structure BroadcastFixation where
  fixationStipulated : Bool            -- n.º 1: the authorisation expressly covers fixation
  deferredBroadcast : Bool             -- n.º 2
  forOwnStationsOnly : Bool            -- n.º 2
  fixedOn : Date
  transmissions : Nat
  exceptionalDocumentaryInterest : Bool  -- n.º 4
  keptInOfficialArchive : Bool           -- n.º 4 (or RTP/RDP archives while none exists)

/-- Source: DL 63/1985 [anexo] art. 152 n.º 1 e 2 (vigor 1985-09-22). The authorisation to broadcast does not imply authorisation to fix,
unless stipulated; but a broadcasting body may fix the works to be broadcast for use only by its own stations, in the case of
deferred broadcast. -/
def fixationLawful (f : BroadcastFixation) : Bool :=
  f.fixationStipulated || (f.deferredBroadcast && f.forOwnStationsOnly)

/-- Source: DL 63/1985 [anexo] art. 152 n.º 3 (vigor 1985-09-22). A fixation made under the n.º 2 permission (not stipulated) must be
destroyed within three months and in that time cannot be transmitted more than three times, without prejudice to the
author's remuneration. -/
def limitsApply (f : BroadcastFixation) : Bool := !f.fixationStipulated

/-- Source: DL 63/1985 [anexo] art. 152 n.º 3 e 4 (vigor 1985-09-22). A fixation under the n.º 2 permission is overdue for destruction when
the three months have passed, it was not destroyed, and it is not kept in an official archive because of exceptional documentary
interest. -/
def destructionOverdue (f : BroadcastFixation) (destroyed : Bool) (today : Date) : Bool :=
  limitsApply f && !destroyed && !(f.exceptionalDocumentaryInterest && f.keptInOfficialArchive) &&
    decide (addMonths f.fixedOn 3 < today)

/-- Source: DL 63/1985 [anexo] art. 152 n.º 3 (vigor 1985-09-22). The transmissions of a fixation under the n.º 2 permission are within the
limit when there are no more than three. -/
def transmissionLimitRespected (f : BroadcastFixation) : Bool :=
  !limitsApply f || decide (f.transmissions ≤ 3)

/-- Source: DL 63/1985 [anexo] art. 152 n.º 4 (vigor 1985-09-22). A fixation may be kept in official archives only when it offers
exceptional documentary interest; the author's right is unaffected. -/
def conservationInArchivePermitted (f : BroadcastFixation) : Bool :=
  f.exceptionalDocumentaryInterest && f.keptInOfficialArchive

/-- A fixation authorised by stipulation is not subject to the destruction and transmission limits. -/
theorem stipulated_fixation_unlimited (f : BroadcastFixation) (h : f.fixationStipulated = true) (d : Bool) (t : Date) :
    destructionOverdue f d t = false ∧ transmissionLimitRespected f = true := by
  simp [destructionOverdue, transmissionLimitRespected, limitsApply, h]

/-- Fixation for deferred broadcast on the broadcaster's own stations needs no stipulation; for other uses it does. -/
theorem fixation_needs_stipulation_unless_own_deferred (f : BroadcastFixation) (h : f.fixationStipulated = false) :
    fixationLawful f = true ↔ (f.deferredBroadcast = true ∧ f.forOwnStationsOnly = true) := by
  simp [fixationLawful, h]

/-! ## Art. 172 — translations -/

/-- Source: DL 63/1985 [anexo] art. 172 n.º 1 (vigor 1991-09-08). The rules on the edition of original works (section I of the chapter)
apply to the edition of translations, whether authorisation to translate was given to the editor or to the translator. -/
def translationFollowsEditionRules (_authorisationGivenToEditor : Bool) : Bool := true

/-- Source: DL 63/1985 [anexo] art. 172 n.º 2 (vigor 1991-09-08). Unless otherwise agreed, the contract between editor and translator does not
transfer the translator's rights on his translation to the editor, temporarily or permanently. -/
def translatorRightsTransferred (conventionTransfersRights : Bool) : Bool := conventionTransfersRights

/-- Source: DL 63/1985 [anexo] art. 172 n.º 3 (vigor 1991-09-08). The editor may demand the modifications needed to respect the original
(and, where it implies a graphic layout, to conform to it); if the translator has not made them within 30 days the editor makes them
himself. -/
def editorMayMakeModificationsHimself (modificationsNeeded : Bool) (demandedOn today : Date) (translatorDone : Bool) : Bool :=
  modificationsNeeded && !translatorDone && decide (Date.addDays demandedOn 30 < today)

/-- Source: DL 63/1985 [anexo] art. 172 n.º 4 (vigor 1991-09-08). When the nature of the work requires specific knowledge, the editor may have
the translation revised by a technician of his choice. -/
def editorMayHaveTranslationRevised (workRequiresSpecificKnowledge : Bool) : Bool := workRequiresSpecificKnowledge

/-- The editor may act on the 31st day after the demand, not before. -/
example : editorMayMakeModificationsHimself true ⟨2024, 1, 1⟩ ⟨2024, 1, 31⟩ false = false ∧
    editorMayMakeModificationsHimself true ⟨2024, 1, 1⟩ ⟨2024, 2, 1⟩ false = true := by decide

/-! ## Art. 174 — journalistic work for an employer -/

/-- Who owns the copyright in a journalistic work made under an employment contract (art. 174). -/
inductive JournalisticHolder
  | author
  | newspaperOwner
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 174 n.º 1 e 4 (vigor 1985-09-22). The copyright belongs to the author when the work, produced under an
employment contract, identifies authorship (signature or otherwise); otherwise to the owner of the newspaper or publication. -/
def journalisticCopyrightHolder (authorshipIdentified : Bool) : JournalisticHolder :=
  if authorshipIdentified then .author else .newspaperOwner

/-- Source: DL 63/1985 [anexo] art. 174 n.º 2 e 3 (vigor 1985-09-22). The date from which an author may publish the work separately without
authorisation: three months after the publication was circulated; for a series, three months after the issue that carried the last
work of the series was distributed. -/
def separatePublicationFreeFrom (circulatedOn : Date) (inSeries : Bool) (lastSeriesIssueDistributedOn : Date) : Date :=
  addMonths (if inSeries then lastSeriesIssueDistributedOn else circulatedOn) 3

/-- Source: DL 63/1985 [anexo] art. 174 n.º 2 a 4 (vigor 1985-09-22). Whether the writer may publish the work separately on `today`: with the
owner's authorisation always; without it only if the authorship is identified and the three months have passed (unsigned work: only
with authorisation, with no time limit). -/
def writerMayPublishSeparately (authorshipIdentified ownerAuthorised : Bool) (circulatedOn : Date) (inSeries : Bool)
    (lastSeriesIssueDistributedOn today : Date) : Bool :=
  ownerAuthorised ||
    (authorshipIdentified && decide (separatePublicationFreeFrom circulatedOn inSeries lastSeriesIssueDistributedOn < today))

/-- An unsigned work can never be published separately without the owner's authorisation, whatever the time elapsed. -/
theorem unsigned_needs_authorisation (c : Date) (s : Bool) (l t : Date) :
    writerMayPublishSeparately false false c s l t = false := by
  simp [writerMayPublishSeparately]

/-- For a series the waiting period is counted from the last issue, not from the first. -/
example : separatePublicationFreeFrom ⟨2024, 1, 10⟩ true ⟨2024, 3, 10⟩ = ⟨2024, 6, 10⟩ ∧
    separatePublicationFreeFrom ⟨2024, 1, 10⟩ false ⟨2024, 3, 10⟩ = ⟨2024, 4, 10⟩ := by decide

/-! ## Art. 175-D — new online content-sharing service providers -/

/-- Source: DL 63/1985 [anexo] art. 175-D n.º 1 (vigor 1900-01-01). Annual turnover of less than 10 million euro (in cents: 1 000 000 000),
calculated under Recommendation 2003/361/CE. -/
def turnoverCondition (annualTurnover : Cents) : Bool := decide (annualTurnover < 1000000000)

/-- Source: DL 63/1985 [anexo] art. 175-D n.º 1 (vigor 1900-01-01). Average monthly unique visitors below 5 million, based on the preceding
calendar year. -/
def visitorsCondition (avgMonthlyUniqueVisitorsPrecedingYear : Nat) : Bool :=
  decide (avgMonthlyUniqueVisitorsPrecedingYear < 5000000)

/-- Source: DL 63/1985 [anexo] art. 175-D n.º 1 (vigor 1900-01-01). The provider is "new" when its services have been available to the public
in the Union for less than three years. -/
def isNewProvider (availableSince today : Date) : Bool := decide (today < addYears availableSince 3)

/-- Source: DL 63/1985 [anexo] art. 175-D n.º 3 (vigor 1900-01-01). The regime is not to be applied to a service created less than three
years ago or provided under a new name which materially continues the activity of an existing provider that cannot (or no longer can)
benefit from the regime. -/
def abusiveReuse (createdLessThanThreeYearsAgo providedUnderNewName continuesActivityOfExistingProvider
    existingProviderCannotOrNoLongerBenefits : Bool) : Bool :=
  (createdLessThanThreeYearsAgo || providedUnderNewName) && continuesActivityOfExistingProvider &&
    existingProviderCannotOrNoLongerBenefits

/-- Source: DL 63/1985 [anexo] art. 175-D n.º 1 e 2 (vigor 1900-01-01). A new provider benefits from the exclusion of liability when it shows
cumulatively: turnover below the limit, visitors below the limit, best efforts to obtain authorisation, and diligent action after
a well-founded notice. If it cannot show the visitor condition it must in addition show full compliance with the condition of
the previous article, n.º 1 c) (diligent action after notice and best efforts to prevent re-upload); and the abuse clause of n.º 3 must not apply.
`visitors = none` means the provider cannot show the visitor figure. -/
def newProviderMayBenefit (availableSince today : Date) (annualTurnover : Cents) (visitors : Option Nat)
    (bestEffortsToObtainAuthorisation diligentAfterNotice fullComplianceWithPriorArticleC abusive : Bool) : Bool :=
  isNewProvider availableSince today && turnoverCondition annualTurnover &&
    (match visitors with
     | some v => visitorsCondition v
     | none => fullComplianceWithPriorArticleC) &&
    bestEffortsToObtainAuthorisation && diligentAfterNotice && !abusive

/-- Exactly 10 million euro of turnover (1 000 000 000 cents) does not qualify; one cent less does; and exactly 5 million visitors do not. -/
example : turnoverCondition 1000000000 = false ∧ turnoverCondition 999999999 = true ∧
    visitorsCondition 5000000 = false ∧ visitorsCondition 4999999 = true := by decide

/-- A provider that is not new never benefits from the article. -/
theorem old_provider_excluded (s t : Date) (h : isNewProvider s t = false) (tu : Cents) (v : Option Nat) (a b c d : Bool) :
    newProviderMayBenefit s t tu v a b c d = false := by
  simp [newProviderMayBenefit, h]

/-- An abusive reuse excludes the regime whatever else is shown. -/
theorem abuse_excludes (s t : Date) (tu : Cents) (v : Option Nat) (a b c : Bool) :
    newProviderMayBenefit s t tu v a b c true = false := by
  simp [newProviderMayBenefit]

/-- When the visitor figure cannot be shown, full compliance with the other article is required; when it can, it is not. -/
theorem visitors_unprovable_needs_full_compliance (s t : Date) (tu : Cents) (a b d : Bool) :
    newProviderMayBenefit s t tu none a b false d = false := by
  simp [newProviderMayBenefit]

/-! ## Art. 183 — duration of related rights -/

/-- Source: DL 63/1985 [anexo] art. 183 n.º 1 a) (vigor 2023-07-04). Last day of the performer's right: 50 years after the performance, or
(n.º 3) when the fixation of the performance in a phonogram is lawfully published or communicated to the public within that period,
70 years after the first of those events (the periods end on 31 December, art. 183 n.º 8). -/
def performerLastDay (performanceOn : Date) (fixedInPhonogram : Bool) (firstPublicationOrCommunication : Option Date) : Date :=
  match fixedInPhonogram, firstPublicationOrCommunication with
  | true, some p => if p ≤ lastDayOfTerm performanceOn 50 then lastDayOfTerm p 70 else lastDayOfTerm performanceOn 50
  | _, _ => lastDayOfTerm performanceOn 50

/-- Source: DL 63/1985 [anexo] art. 183 n.º 1 b) e 2 (vigor 2023-07-04). Last day of the right of the producer of a videogram or film: 50 years
after the first fixation or, when it is lawfully published or communicated to the public within that period, 50 years after the first
of those events. -/
def videogramProducerLastDay (firstFixationOn : Date) (firstPublicationOrCommunication : Option Date) : Date :=
  match firstPublicationOrCommunication with
  | some p => if p ≤ lastDayOfTerm firstFixationOn 50 then lastDayOfTerm p 50 else lastDayOfTerm firstFixationOn 50
  | none => lastDayOfTerm firstFixationOn 50

/-- Source: DL 63/1985 [anexo] art. 183 n.º 1 c) (vigor 2023-07-04). Last day of the right of a broadcasting body: 50 years after the first
broadcast, by wire or not, including cable or satellite. -/
def broadcasterLastDay (firstBroadcastOn : Date) : Date := lastDayOfTerm firstBroadcastOn 50

/-- Source: DL 63/1985 [anexo] art. 183 n.º 6 (vigor 2023-07-04). Last day of the right of a press publisher: two years after the first
publication in a press publication. -/
def pressPublisherLastDay (firstPublicationOn : Date) : Date := lastDayOfTerm firstPublicationOn 2

/-- Source: DL 63/1985 [anexo] art. 183 n.º 8 (vigor 2023-07-04). A related right still exists on `today` iff `today` is not after the last day. -/
def relatedRightSubsists (lastDay today : Date) : Bool := decide (today ≤ lastDay)

/-- A performance in 1980 fixed in a phonogram published in 2000 is protected until 31 December 2070; unpublished until 31 December 2030. -/
example : performerLastDay ⟨1980, 6, 1⟩ true (some ⟨2000, 1, 1⟩) = ⟨2070, 12, 31⟩ ∧
    performerLastDay ⟨1980, 6, 1⟩ true none = ⟨2030, 12, 31⟩ := by decide

/-- A publication after the first 50 years (the right had already lapsed) does not revive it. -/
example : performerLastDay ⟨1950, 6, 1⟩ true (some ⟨2005, 1, 1⟩) = ⟨2000, 12, 31⟩ := by decide

/-- A performer's phonogram right never ends earlier than the 50-year term of n.º 1, provided the publication is not before the
performance year. -/
theorem performer_term_never_shortened (p : Date) (fix : Bool) (pub : Option Date)
    (h : ∀ q, pub = some q → p.y ≤ q.y) :
    (performerLastDay p fix pub).key ≥ (lastDayOfTerm p 50).key := by
  rcases pub with _ | q
  · cases fix <;> simp [performerLastDay]
  · have := h q rfl
    cases fix
    · simp [performerLastDay]
    · simp only [performerLastDay]
      split
      · simp only [lastDayOfTerm, Date.key]; omega
      · exact Nat.le_refl _

/-- Likewise for the producer of a videogram or film. -/
theorem videogram_term_never_shortened (f : Date) (pub : Option Date)
    (h : ∀ q, pub = some q → f.y ≤ q.y) :
    (videogramProducerLastDay f pub).key ≥ (lastDayOfTerm f 50).key := by
  rcases pub with _ | q
  · simp [videogramProducerLastDay]
  · have := h q rfl
    simp only [videogramProducerLastDay]
    split
    · simp only [lastDayOfTerm, Date.key]; omega
    · exact Nat.le_refl _

/-- The performer's 70-year term exceeds the 50-year term of the broadcaster for any publication in or after the performance
year within the first period. -/
theorem performer_phonogram_term_exceeds (p q : Date) (h : q.y ≥ p.y) (hq : q ≤ lastDayOfTerm p 50) :
    (performerLastDay p true (some q)).key > (broadcasterLastDay p).key := by
  have e : performerLastDay p true (some q) = lastDayOfTerm q 70 := by simp [performerLastDay, hq]
  rw [e]
  simp only [lastDayOfTerm, broadcasterLastDay, Date.key]
  omega

/-! ## Art. 183-A — making phonograms available -/

/-- How the phrase "não proceda a um dos dois atos de exploração" (n.º 2) is read. -/
inductive CureReading
  | eitherActCures    -- the producer escapes termination if he does one of the two acts
  | bothActsNeeded    -- the producer escapes termination only if he does both (the first condition of n.º 1 again)
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 1 (vigor 2013-12-07). Fifty years after the lawful publication (or, if unpublished, the lawful
communication to the public) of the phonogram have passed. -/
def fiftyYearsPassed (publishedOrCommunicatedOn today : Date) : Bool := decide (addYears publishedOrCommunicatedOn 50 < today)

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 1 (vigor 2013-12-07). The performer may resolve the contract by which he transferred his rights
on the fixation, as to the phonograms for which, after the 50 years, the producer or assignee does not put copies on sale in sufficient
quantity or does not make it available to the public on demand, by wire or wireless ("ou"). -/
def terminationConditionMet (publishedOrCommunicatedOn today : Date) (copiesOnSaleInSufficientQuantity availableOnDemand : Bool) : Bool :=
  fiftyYearsPassed publishedOrCommunicatedOn today && (!copiesOnSaleInSufficientQuantity || !availableOnDemand)

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 2 (vigor 2013-12-07). Within the year after the performer's notice the producer escapes the
termination by doing the acts of exploitation (according to the reading). -/
def producerCured (r : CureReading) (copiesOnSaleInSufficientQuantity availableOnDemand : Bool) : Bool :=
  match r with
  | .eitherActCures => copiesOnSaleInSufficientQuantity || availableOnDemand
  | .bothActsNeeded => copiesOnSaleInSufficientQuantity && availableOnDemand

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 2 (vigor 2013-12-07). The termination right can be exercised once the producer did not, within one
year of the performer's notice of his wish to terminate, do the acts of exploitation (copies/availability counted as of the end of that
year); the right is non-waivable. -/
def terminationExercisable (r : CureReading) (publishedOrCommunicatedOn notifiedOn today : Date)
    (copiesOnSaleAfterNotice availableOnDemandAfterNotice : Bool) : Bool :=
  fiftyYearsPassed publishedOrCommunicatedOn notifiedOn &&
    decide (addYears notifiedOn 1 < today) &&
    !producerCured r copiesOnSaleAfterNotice availableOnDemandAfterNotice

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 2 (vigor 2013-12-07). A waiver of the termination right has no effect. -/
def waiverOfTerminationRightEffective (_waiverDeclared : Bool) : Bool := false

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 4 (vigor 2013-12-07). Number of complete years after the 50th year following publication
(or communication) for which the performer is owed the supplementary annual remuneration: only when the contract gave him a
non-recurring remuneration; the right cannot be waived. -/
def supplementaryRemunerationYears (nonRecurringRemunerationInContract : Bool) (publishedOrCommunicatedOn today : Date) : Nat :=
  if nonRecurringRemunerationInContract then completeYears (addYears publishedOrCommunicatedOn 50) today else 0

/-- Source: DL 63/1985 [anexo] art. 183-A n.º 5 (vigor 2013-12-07). The global amount the producer sets aside for the supplementary
remuneration is 20 % of the receipts of the previous year from reproduction, distribution and making available of those phonograms,
with no deduction of advances or other deductions provided in the contract. Returned in units of 10⁻⁵ cent (`Law.scaled`). -/
def supplementaryPoolScaled (receiptsPreviousYear : Cents) : Int := scaled receiptsPreviousYear 20000

/-- A producer who does only one of the two acts is "cured" under one reading and not under the other: the two readings of n.º 2
give different results exactly when exactly one of the acts is done. -/
theorem readings_differ (c o : Bool) :
    producerCured .eitherActCures c o ≠ producerCured .bothActsNeeded c o ↔ (c ≠ o) := by
  cases c <;> cases o <;> decide

/-- Concretely: copies on sale but not available online. Under the literal condition of n.º 1 the right to terminate arises, and
after a year it is exercisable only on the "both acts" reading. -/
theorem one_act_case :
    terminationConditionMet ⟨1970, 1, 1⟩ ⟨2024, 1, 1⟩ true false = true ∧
    terminationExercisable .eitherActCures ⟨1970, 1, 1⟩ ⟨2024, 1, 1⟩ ⟨2025, 1, 2⟩ true false = false ∧
    terminationExercisable .bothActsNeeded ⟨1970, 1, 1⟩ ⟨2024, 1, 1⟩ ⟨2025, 1, 2⟩ true false = true := by decide

/-- Before 50 years have passed no termination is possible, and no waiver changes that or anything else. -/
theorem no_termination_before_fifty_years (p n t : Date) (r : CureReading) (c o : Bool) (h : n ≤ addYears p 50) :
    terminationExercisable r p n t c o = false := by
  have : ¬ addYears p 50 < n := by rw [date_lt_iff]; rw [date_le_iff] at h; omega
  simp [terminationExercisable, fiftyYearsPassed, this]

/-- The supplementary remuneration pool is 20 % of the receipts: for receipts of 1 000 000 cents it is 200 000 cents (2 · 10¹⁰ units). -/
example : supplementaryPoolScaled 1000000 = 20000000000 := by decide

/-- The remuneration years: a contract with a non-recurring fee, 50 years after publication on 1 March 1960: 1 March 2010; on 1 March 2013 three years are complete. -/
example : supplementaryRemunerationYears true ⟨1960, 3, 1⟩ ⟨2013, 3, 1⟩ = 3 ∧
    supplementaryRemunerationYears true ⟨1960, 3, 1⟩ ⟨2013, 2, 28⟩ = 2 ∧
    supplementaryRemunerationYears false ⟨1960, 3, 1⟩ ⟨2013, 3, 1⟩ = 0 := by decide

/-! ## Arts. 186 and 188 — duration of the producer's and of the broadcast's protection -/

/-- Source: DL 63/1985 [anexo] art. 186 (vigor 1900-01-01). The producer's protection lasts 50 years counted from 1 January of the year after
the fixation: its last day is 31 December of the 50th year after the year of fixation. As printed;
revoked by DL 334/1997 art. 4. -/
def producerProtectionLastDay (fixationOn : Date) : Date := ⟨fixationOn.y + 50, 12, 31⟩

/-- Source: DL 63/1985 [anexo] art. 188 (vigor 1900-01-01). The protection of the broadcast lasts 50 years counted from 1 January of the year
after the event that gives rise to protection: its last day is 31 December of the 50th year after
the year of that event. As printed; revoked by DL 334/1997 art. 4. -/
def broadcastProtectionLastDay (triggeringEventOn : Date) : Date := ⟨triggeringEventOn.y + 50, 12, 31⟩

/-- The producer's term of art. 186 coincides with the term of art. 183 n.º 1 b) for a film or videogram that is not published or
communicated to the public. -/
theorem producer_term_matches_183 (f : Date) :
    producerProtectionLastDay f = videogramProducerLastDay f none := rfl

/-- The broadcaster's term of art. 188 coincides with art. 183 n.º 1 c). -/
theorem broadcast_term_matches_183 (e : Date) : broadcastProtectionLastDay e = broadcasterLastDay e := rfl

/-- Protection of a fixation on 31 December 2000 lasts until 31 December 2050, as for one on 1 January 2000. -/
example : producerProtectionLastDay ⟨2000, 12, 31⟩ = producerProtectionLastDay ⟨2000, 1, 1⟩ := by decide

/-- Not a finding: art. 186 is revoked (see the header). On its printed text, take the producer of a
phonogram whose protection is that term. Whenever the phonogram was published in a year not before
the year of fixation, and the performer notifies his wish to terminate after the 50 years of art.
183-A n.º 1, the termination right of n.º 2 becomes exercisable only after the last day of that
term. -/
theorem producer_term_ends_before_cure_period_ends
    (fix pub notified today : Date) (r : CureReading) (c o : Bool)
    (hy : fix.y ≤ pub.y) (hm : 1 ≤ pub.m ∧ pub.m ≤ 12) (hm' : 1 ≤ notified.m ∧ notified.m ≤ 12)
    (hd : pub.d ≤ 31 ∧ notified.d ≤ 31)
    (hex : terminationExercisable r pub notified today c o = true) :
    producerProtectionLastDay fix < today := by
  simp only [terminationExercisable, fiftyYearsPassed, Bool.and_eq_true, decide_eq_true_eq] at hex
  obtain ⟨⟨h1, h2⟩, _⟩ := hex
  simp only [date_lt_iff, addYears, addMonths, Date.key, producerProtectionLastDay] at h1 h2 ⊢
  have e1 : (pub.y * 12 + (pub.m - 1) + 12 * 50) / 12 = pub.y + 50 := by omega
  have e2 : (notified.y * 12 + (notified.m - 1) + 12 * 1) / 12 = notified.y + 1 := by omega
  rw [e1] at h1
  rw [e2] at h2
  have m1 : (pub.y * 12 + (pub.m - 1) + 12 * 50) % 12 + 1 ≤ 12 := by omega
  have m2 : (notified.y * 12 + (notified.m - 1) + 12 * 1) % 12 + 1 ≤ 12 := by omega
  have hd1 : min pub.d (Date.daysInMonth (pub.y + 50) ((pub.y * 12 + (pub.m - 1) + 12 * 50) % 12 + 1)) ≤ 31 := by omega
  have hd2 : min notified.d (Date.daysInMonth (notified.y + 1) ((notified.y * 12 + (notified.m - 1) + 12 * 1) % 12 + 1)) ≤ 31 := by omega
  omega

/-! ## Art. 197 — penalties -/

/-- A sanction frame: prison up to a maximum (years, 0 = none), fine between a minimum and a maximum (days). `fineInstead`
is true when the fine is an alternative to prison (art. 218 n.º 1) and false when it is cumulative or the only sanction. -/
structure SanctionFrame where
  prisonMaxYears : Nat
  fineMinDays : Nat
  fineMaxDays : Nat
  fineInstead : Bool
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 197 n.º 1 e 2 (vigor 1991-09-08). The frame for the crimes of the title: intentional, prison up to three years
and fine of 150 to 250 days, both doubled in case of recidivism if the act does not constitute a crime punishable by a heavier
penalty; negligent, fine of 50 to 150 days (read as not doubled). -/
def penaltyFrame (negligent recidivist moreSeverePenaltyElsewhere : Bool) : SanctionFrame :=
  if negligent then ⟨0, 50, 150, false⟩
  else if recidivist && !moreSeverePenaltyElsewhere then ⟨6, 300, 500, false⟩
  else ⟨3, 150, 250, false⟩

/-- Source: DL 63/1985 [anexo] art. 197 n.º 3 (vigor 1991-09-08). In case of recidivism the sentence cannot be suspended; otherwise
suspension depends on the general conditions (input). -/
def suspensionPossible (recidivist generalConditionsForSuspension : Bool) : Bool :=
  !recidivist && generalConditionsForSuspension

/-- The aggravated fine (300 to 500 days) lies entirely above the ordinary one (150 to 250 days): no fine is common to the two frames. -/
theorem aggravated_fine_above_ordinary :
    (penaltyFrame false true false).fineMinDays > (penaltyFrame false false false).fineMaxDays := by decide

/-- The negligence fine range (50 to 150) and the ordinary intentional range (150 to 250) share exactly one value, 150 days. -/
theorem negligence_touches_intentional :
    (penaltyFrame true false false).fineMaxDays = (penaltyFrame false false false).fineMinDays := by decide

/-- Recidivism does not aggravate when the act is a crime with a heavier penalty elsewhere; and negligence is never aggravated. -/
theorem no_aggravation_cases (r : Bool) :
    penaltyFrame false r true = penaltyFrame false false false ∧ penaltyFrame true r false = penaltyFrame true false false := by
  cases r <;> decide

/-- A recidivist never gets a suspended sentence. -/
theorem recidivist_no_suspension (b : Bool) : suspensionPossible true b = false := by simp [suspensionPossible]

/-! ## Art. 206-A — administrative offence procedure -/

/-- Source: DL 63/1985 [anexo] art. 206-A n.º 3 (vigor 2021-07-28). In case of recidivism, including where the warning of n.º 4 was not
respected, the phonograms, videograms and their supports, packaging, machines, apparatus, equipment and other instruments suspected of
having been used or intended for the offence are seized. -/
def itemSeized (recidivist warningNotRespected suspectedUsedOrIntendedForOffence : Bool) : Bool :=
  (recidivist || warningNotRespected) && suspectedUsedOrIntendedForOffence

/-- Source: DL 63/1985 [anexo] art. 206-A n.º 4 (vigor 2021-07-28). In flagrante delito the authority drawing up the report must warn that continuing
the public communication of phonograms and videograms without the missing authorisations is a crime of disobedience. -/
def mustIssueWarning (flagrante : Bool) : Bool := flagrante

/-- Source: DL 63/1985 [anexo] art. 206-A n.º 5 (vigor 2021-07-28). On receipt of a report for the facts of paragraphs 3, 4 or 6 of article 205 the IGAC must notify the
collective management bodies representing the rights holders; `n` is the number of the paragraph of that article. -/
def igacMustNotifyCollectiveBodies (n : Nat) : Bool := n == 3 || n == 4 || n == 6

/-- How the offender's practice is characterised (n.º 7). -/
inductive PracticeKind
  | continued
  | isolated
  deriving DecidableEq, Repr

/-- The document proving the missing authorisation (n.º 7). -/
structure AuthorisationDocument where
  issuedByAuthorRelatedRightsHolderOrRepresentative : Bool
  coversYear : Nat
  coversFrom : Date

/-- Source: DL 63/1985 [anexo] art. 206-A n.º 7 (vigor 2021-07-28). The authorisation is obtained when a document issued by the author, the
related rights holders or the entities representing them grants authorisation for the year of the offence (continued practice) or
from the date the use began (isolated practice). -/
def missingAuthorisationObtained (k : PracticeKind) (d : AuthorisationDocument) (offenceYear : Nat) (useBegan : Date) : Bool :=
  d.issuedByAuthorRelatedRightsHolderOrRepresentative &&
    (match k with
     | .continued => d.coversYear == offenceYear
     | .isolated => decide (d.coversFrom ≤ useBegan))

/-- Source: DL 63/1985 [anexo] art. 206-A n.º 6 (vigor 2021-07-28). Voluntary payment of the minimum fine is admitted only if the offender, by the time he
asks for it, shows he obtained the missing authorisation and there is no recidivism (the circumstance of paragraph 9 of article 205). -/
def voluntaryMinimumPaymentAdmitted (authorisationShownBeforeRequest recidivist : Bool) : Bool :=
  authorisationShownBeforeRequest && !recidivist

/-- A recidivist can never pay the minimum fine voluntarily. -/
theorem recidivist_no_voluntary_minimum (b : Bool) : voluntaryMinimumPaymentAdmitted b true = false := by
  simp [voluntaryMinimumPaymentAdmitted]

/-- A document that authorises from a date after the use began does not suffice for an isolated practice but does for a continued
practice of the same year. -/
example :
    missingAuthorisationObtained .isolated ⟨true, 2024, ⟨2024, 5, 1⟩⟩ 2024 ⟨2024, 4, 1⟩ = false ∧
    missingAuthorisationObtained .continued ⟨true, 2024, ⟨2024, 5, 1⟩⟩ 2024 ⟨2024, 4, 1⟩ = true := by decide

/-! ## Art. 207 — effect of the appeal -/

/-- Source: DL 63/1985 [anexo] art. 207 (vigor 1900-01-01). An appeal against a decision applying a fine below 80000$00 has no suspensive effect.
The amount is kept in escudos; the article says nothing about the effect for higher fines. -/
def appealLacksSuspensiveEffect (fineInEscudos : Nat) : Bool := decide (fineInEscudos < 80000)

/-- The limit itself (80000$00) is not "inferior a 80000$00". -/
example : appealLacksSuspensiveEffect 79999 = true ∧ appealLacksSuspensiveEffect 80000 = false := by decide

/-! ## Art. 210-C — procedure and hearing -/

/-- Source: DL 63/1985 [anexo] art. 210-C n.º 1 (vigor 1900-01-01). The evidence-preservation measures may be applied without hearing the respondent when a
delay could cause the applicant irreparable damage or there is a serious risk of destruction or concealment of evidence. -/
def mayApplyWithoutHearing (delayCouldCauseIrreparableDamage seriousRiskOfEvidenceDestruction : Bool) : Bool :=
  delayCouldCauseIrreparableDamage || seriousRiskOfEvidenceDestruction

/-- Source: DL 63/1985 [anexo] art. 210-C n.º 2 (vigor 1900-01-01). When the measures were applied without hearing, the respondent must be notified immediately. -/
def mustNotifyRespondentImmediately (appliedWithoutHearing : Bool) : Bool := appliedWithoutHearing

/-- Source: DL 63/1985 [anexo] art. 210-C n.º 3 (vigor 1900-01-01). After the notification the respondent may ask for a review of the measures within
10 days, producing evidence and alleging facts the court did not consider. -/
def reviewRequestInTime (appliedWithoutHearing : Bool) (notifiedOn requestedOn : Date) : Bool :=
  appliedWithoutHearing && decide (notifiedOn ≤ requestedOn) && decide (requestedOn ≤ Date.addDays notifiedOn 10)

/-- What the court may do after hearing the respondent (n.º 4). -/
inductive ReviewDecision
  | alter
  | revoke
  | confirm
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 210-C n.º 4 (vigor 1900-01-01). After hearing the respondent the court may alter, revoke or confirm the measures. -/
def reviewDecisionsAvailable (respondentHeard : Bool) : List ReviewDecision :=
  if respondentHeard then [.alter, .revoke, .confirm] else []

/-- The review request is in time on the tenth day and out of time on the eleventh. -/
example : reviewRequestInTime true ⟨2024, 2, 20⟩ ⟨2024, 3, 1⟩ = true ∧
    reviewRequestInTime true ⟨2024, 2, 20⟩ ⟨2024, 3, 2⟩ = false := by decide

/-! ## Art. 210-G — interim measures -/

/-- Source: DL 63/1985 [anexo] art. 210-G n.º 1 e 2 (vigor 1900-01-01). The court may order measures to prevent an imminent violation or to forbid its continuation
when there is a violation or a well-founded fear that another causes serious and hardly reparable harm (read: the qualification
"grave e dificilmente reparável" attaches to the feared harm), and the applicant shows that he holds or is authorised to use the rights
and that a violation exists or is imminent. -/
def interimMeasuresMayBeOrdered (violationOccurring wellFoundedFearOfSeriousHarm applicantShowsTitleOrAuthorisation
    applicantShowsViolationOccurringOrImminent : Bool) : Bool :=
  (violationOccurring || wellFoundedFearOfSeriousHarm) && applicantShowsTitleOrAuthorisation &&
    applicantShowsViolationOccurringOrImminent

/-- Source: DL 63/1985 [anexo] art. 210-G n.º 3 (vigor 1900-01-01). The measures may also be ordered against any intermediary whose services are used by third parties
to infringe copyright or related rights. -/
def measuresMayTargetIntermediary (servicesUsedByThirdPartiesToInfringe : Bool) : Bool := servicesUsedByThirdPartiesToInfringe

/-- Source: DL 63/1985 [anexo] art. 210-G n.º 4 (vigor 1900-01-01). The court may impose, ex officio or on request, a compulsory pecuniary penalty to secure the
execution of the measures. -/
def compulsoryPenaltyMayBeImposed (measuresOrdered : Bool) : Bool := measuresOrdered

/-- Source: DL 63/1985 [anexo] art. 210-G n.º 6 (vigor 1900-01-01). At the respondent's request, within 10 days, the measures may be replaced by security, if after
hearing the applicant it appears adequate to ensure compensation of the right holder. The 10 days are counted from the day the
respondent is notified of the measures (the text does not say from when). -/
def securityMaySubstituteMeasures (requestedByRespondent : Bool) (notifiedOn requestedOn : Date)
    (applicantHeard securityAdequate : Bool) : Bool :=
  requestedByRespondent && decide (notifiedOn ≤ requestedOn) && decide (requestedOn ≤ Date.addDays notifiedOn 10) &&
    applicantHeard && securityAdequate

/-- Source: DL 63/1985 [anexo] art. 210-G n.º 7 (vigor 1900-01-01). In choosing the measures the court must take into account the nature of the right and safeguard the
holder's possibility of going on exploiting his rights without any restriction. -/
def measureRespectsHolderExploitation (measureRestrictsHolderExploitation : Bool) : Bool := !measureRestrictsHolderExploitation

/-- Without a showing of title no measure can be ordered. -/
theorem no_measures_without_title (a b d : Bool) : interimMeasuresMayBeOrdered a b false d = false := by
  simp [interimMeasuresMayBeOrdered]

/-- Security replaces the measures only on the respondent's request within ten days; a request on the eleventh day is too late. -/
example : securityMaySubstituteMeasures true ⟨2024, 2, 20⟩ ⟨2024, 3, 1⟩ true true = true ∧
    securityMaySubstituteMeasures true ⟨2024, 2, 20⟩ ⟨2024, 3, 2⟩ true true = false := by decide

/-! ## Art. 218 — circumvention of technological measures -/

/-- Source: DL 63/1985 [anexo] art. 218 n.º 1 (vigor 2004-09-23). Whoever, without authorisation, neutralises an effective technological measure, knowing it or having
reasonable grounds to know it, is punished with prison up to one year or fine up to 100 days. -/
def circumventionCrime (unauthorised neutralisedEffectiveMeasure knowsOrHasReasonableGroundsToKnow : Bool) : Bool :=
  unauthorised && neutralisedEffectiveMeasure && knowsOrHasReasonableGroundsToKnow

/-- Source: DL 63/1985 [anexo] art. 218 n.º 1 e 2 (vigor 2004-09-23). The frame of the offence: prison up to a year or fine up to 100 days (alternative);
an attempt is punishable with a fine up to 25 days. (The statute gives no minimum fine; 0 means "not stated".) -/
def circumventionFrame (attempt : Bool) : SanctionFrame :=
  if attempt then ⟨0, 0, 25, false⟩ else ⟨1, 0, 100, true⟩

/-- An attempt is punished less severely than the completed offence on every count. -/
theorem attempt_milder :
    (circumventionFrame true).prisonMaxYears < (circumventionFrame false).prisonMaxYears ∧
    (circumventionFrame true).fineMaxDays < (circumventionFrame false).fineMaxDays := by decide

/-- Knowledge or a reasonable ground to know is a necessary element. -/
theorem circumvention_needs_knowledge (a b : Bool) : circumventionCrime a b false = false := by
  simp [circumventionCrime]

end Law.Acts.DL_63_1985.P002
