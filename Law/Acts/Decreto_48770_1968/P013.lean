import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto 48770/1968: model cemetery regulations (Anexo I, municipal; Anexo II, parish), selected articles

The decree publishes two model regulations: Anexo I (`[anexo]`, cemeteries of the Câmara Municipal) and Anexo II
(`[anexo2]`, cemeteries of the Junta de Freguesia). The articles of this batch are word-for-word the same in both
annexes except for the granting/acting body (art. 17 § 2.º, 23 § 1.º: "Câmara Municipal"/"Câmara" vs "Junta de
Freguesia"/"Junta"), so each definition encodes both annexes and cites both.

## Articles formalized
* 9 (both annexes): no inhumation or sealing in a lead/zinc coffin before 24 hours from death and before the death
  record; § único exception (special circumstances + written authorization of the sanitary authority).
* 12 (both): deposit of corpses without documents; report after 24 hours of deposit or at once on advanced
  decomposition.
* 15 (both): plot capacity (90 bodies, or 300 in the variant for large urban centres); spacing ≥ 0,40 m, access ≥ 0,60 m.
* 17 (both): temporary (5-year) and perpetual graves; grantor; separate plots.
* 19 (both): coffins allowed in perpetual graves; exhumation for new inhumation; two lead/zinc burials.
* 22 (both): ban on opening a grave before 5 years, and its two exceptions.
* 23 (both): exhumation after 5 years; notice period (left blank "..." in the model, a parameter); default outcome.
* 24 (both): soft parts not consumed: re-cover for successive 5-year periods; no new burial before consumption.
* 27, 29, 31, 35, 42, 43, 51, 53 (Anexo I): definition of trasladação and the 5-year/lead-zinc rule; who may request
  it; trasladações exempt from alvará; payment and deposit deadlines of perpetual concessions and the sanction;
  abandonment and prescription of jazigos; minimum size of chapel jazigos; conservation works.

## Modelling choices and readings
* Years are counted by calendar anniversary: `atLeastYears a k t` holds from the date with the same day and month
  `k` years after `a` (a 29 February start compares through the date key, so it matures on 1 March in common years).
  "superior a dez anos" (42) is read strictly (`moreThanYears`). Hours are natural numbers.
* The blanks of the model ("no prazo de ... dias" 23 § 1.º, 35; "cemitério municipal de ..." 31) are parameters.
* 15: the "Ou (para os cemitérios de grandes aglomerados urbanos)" variant is a `Bool` (`largeUrban`).
  Lengths in centimetres.
* 9 § único lifts only the 24-hour wait, never the prior death record (`death_record_never_waived`).
* 19 § 2.º 2: "removeram para ossário ou tenham ficado sepultadas abaixo do primeiro caixão e este se enterrou a
  profundidade que exceda os limites fixados no artigo 14.º" — the depth clause is read as qualifying the second
  alternative only (reading N); flag `depthQualifiesBoth` gives the other reading; `art19_readings_differ`.
  The art. 14 limits are minimum depths (1,15 m adults, 1 m children), defined locally; "exceda" is strict.
* 29 § único: descendants count only if "maiores ou emancipados"; if there is neither a spouse nor such descendants,
  the nearest relative may request. "maioria" is a strict majority of those descendants; `art29_tie_blocks` shows an
  even split leaves only the executor (with a testamentary provision) able to request.
* 35: the deposit route (§ 1.º) runs 8 days from the inhumation; § 2.º sanctions both deadlines.
* 42 § 1.º: the 10 years run from the later of the last inhumation and the most recent works; interruption under the
  civil law is a `Bool` input. "não sejam conhecidos ou residam em parte incerta" is one `Bool`.
* 42: the sixty days to claim the jazigo end passed from a Sunday or holiday (Código Civil arts.
  279 e) and 296); the ten years are a duration and do not pass. The other reading: the sixty days
  do not pass either, as their end completes a prescription.
* 23 § 1.º and 35: the end of the notice period, of the fee period and of the eight days passes from
  a Sunday or holiday (same articles, `passaFim`). The «oito dias» of 35 § 1.º are counted as
  eight days; in the other reading (Código Civil, art. 279 d)) they are one week.
* 53: "pelo menos de oito em oito anos" is read as overdue when more than 8 years (plus any § 3.º extension) have
  passed since the last works; "sempre que as circunstâncias o imponham" is a `Bool`.

## Notes (not findings)
* DB text slips that change nothing: "enumações" (Anexo I 19 § 1.º, "inumações" in Anexo II) and "ante" (Anexo I 22).
* 42/53: a concessionaire who keeps to the 8-year conservation cycle can never reach the 10 idle years of art. 42
  (`art53_compliance_blocks_art42`); the two rules are consistent.
* 22 is consistent with 19 § 1.º and 23: whatever 23 or 19 § 1.º allows after 5 years, 22 does not forbid
  (`art22_allows_art23`).

## Findings
None.

## Left out
Who publishes notices and how (23 § 1.º, 42 § 2.º plaque, 43 publicity), the art. 44 ruin procedure invoked by 53 § 1.º,
the "providências adequadas" of 12 § único.
-/

namespace Law.Acts.Decreto_48770_1968.P013

open Law
open Law.Prazos (calendario ccEnd passaFim)

/-! ## Time helpers -/

/-- The date with the same day and month `k` years after `a` (compared through `Date.key`). -/
def addYears (a : Date) (k : Nat) : Date := ⟨a.y + k, a.m, a.d⟩

/-- At least `k` calendar years have passed from `a` to `t`. -/
def atLeastYears (a : Date) (k : Nat) (t : Date) : Bool := decide (addYears a k ≤ t)

/-- More than `k` calendar years have passed from `a` to `t`. -/
def moreThanYears (a : Date) (k : Nat) (t : Date) : Bool := decide (addYears a k < t)

theorem lt_key (a b : Date) : (a < b) = (a.key < b.key) := rfl
theorem le_key (a b : Date) : (a ≤ b) = (a.key ≤ b.key) := rfl

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-! ## Article 9: minimum wait before inhumation or sealing -/

/-- Source: Decreto 48770/1968 [anexo] art. 9 e [anexo2] art. 9 (vigor 1900-01-01). Minimum hours after death. -/
def minHoursBeforeInhumation : Nat := 24

/-- Source: Decreto 48770/1968 [anexo] art. 9 e [anexo2] art. 9 (vigor 1900-01-01). Inhumation or sealing in a
lead/zinc coffin is allowed only after the death record and after 24 hours, or earlier under the § único exception
(special circumstances and written authorization of the competent sanitary authority). -/
def mayInhumeOrSeal (hoursSinceDeath : Nat) (deathRecorded specialCircumstances writtenSanitaryAuth : Bool) : Bool :=
  deathRecorded && (decide (minHoursBeforeInhumation ≤ hoursSinceDeath) ||
    (specialCircumstances && writtenSanitaryAuth))

/-- The § único only shortens the wait: without the death record nothing may be done. -/
theorem death_record_never_waived (h : Nat) (s a : Bool) : mayInhumeOrSeal h false s a = false := rfl

/-- Before 24 hours, the written authorization is necessary. -/
theorem early_needs_authorization (h : Nat) (r s : Bool) (hh : h < 24) :
    mayInhumeOrSeal h r s false = false := by
  cases r <;> simp [mayInhumeOrSeal, minHoursBeforeInhumation] <;> omega

/-! ## Article 12: corpses without documents -/

/-- Source: Decreto 48770/1968 [anexo] art. 12 e [anexo2] art. 12 (vigor 1900-01-01). While the legal documents are
missing or insufficient the corpse stays in deposit; the services must report to the sanitary or police authorities
once 24 hours of deposit have passed, or at any moment if decomposition is advanced, while documents are missing. -/
def mustReportToAuthorities (documentsRegular : Bool) (hoursInDeposit : Nat) (advancedDecomposition : Bool) : Bool :=
  !documentsRegular && (decide (24 ≤ hoursInDeposit) || advancedDecomposition)

/-- Source: Decreto 48770/1968 [anexo] art. 12 e [anexo2] art. 12 (vigor 1900-01-01). The corpse remains in deposit
until the documents are regularised. -/
def staysInDeposit (documentsRegular : Bool) : Bool := !documentsRegular

/-! ## Article 15: plots -/

/-- Source: Decreto 48770/1968 [anexo] art. 15 e [anexo2] art. 15 (vigor 1900-01-01). Maximum bodies per plot:
90, or 300 in the variant for cemeteries of large urban centres. -/
def maxBodiesPerPlot (largeUrban : Bool) : Nat := if largeUrban then 300 else 90

/-- Source: Decreto 48770/1968 [anexo] art. 15 e [anexo2] art. 15 (vigor 1900-01-01). Plot layout: capacity, gaps
between graves and to the plot sides at least 0,40 m, access to each grave at least 0,60 m wide (centimetres). -/
def plotLayoutOk (largeUrban : Bool) (bodies minGapCm minAccessCm : Nat) : Bool :=
  decide (bodies ≤ maxBodiesPerPlot largeUrban) && decide (40 ≤ minGapCm) && decide (60 ≤ minAccessCm)

/-! ## Article 14 (outside the batch, used by 19 § 2.º and 23 § 2.º) -/

/-- Source: Decreto 48770/1968 [anexo] art. 14 e [anexo2] art. 14 (vigor 1900-01-01). Minimum grave depth in
centimetres: 1,15 m for adults, 1 m for children. -/
def minDepthCm (adult : Bool) : Nat := if adult then 115 else 100

/-! ## Article 17: kinds of graves -/

inductive GraveKind | temporary | perpetual
  deriving DecidableEq, Repr

inductive Annex | municipal | parish
  deriving DecidableEq, Repr

inductive Body | camaraMunicipal | juntaFreguesia
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo] art. 17 § 1.º e [anexo2] art. 17 § 1.º (vigor 1900-01-01). Legal period of
inhumation in a temporary grave, in years. -/
def inhumationPeriodYears : Nat := 5

/-- Source: Decreto 48770/1968 [anexo] art. 17 § 1.º e [anexo2] art. 17 § 1.º (vigor 1900-01-01). A temporary grave
may be exhumed once 5 years have passed since the inhumation. -/
def temporaryMayBeExhumed (inhumation now : Date) : Bool := atLeastYears inhumation inhumationPeriodYears now

/-- Source: Decreto 48770/1968 [anexo] art. 17 § 2.º e [anexo2] art. 17 § 2.º (vigor 1900-01-01). Body granting
perpetual graves (on request): the Câmara Municipal in Anexo I, the Junta de Freguesia in Anexo II. -/
def perpetualGrantor : Annex → Body
  | .municipal => .camaraMunicipal
  | .parish => .juntaFreguesia

/-- Source: Decreto 48770/1968 [anexo] art. 17 § 3.º e [anexo2] art. 17 § 3.º (vigor 1900-01-01). Perpetual graves
lie in plots distinct from those of temporary graves: a plot holds one kind only. -/
def plotKindsOk (kinds : List GraveKind) : Bool :=
  kinds.all (· == .temporary) || kinds.all (· == .perpetual)

/-! ## Article 19: perpetual graves -/

inductive CoffinMaterial | wood | lead | zinc
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo] art. 19 e [anexo2] art. 19 (vigor 1900-01-01). Inhumation in perpetual graves
is allowed in wooden, lead or zinc coffins. -/
def perpetualCoffinAllowed : CoffinMaterial → Bool
  | .wood | .lead | .zinc => true

/-- Source: Decreto 48770/1968 [anexo] art. 19 § 1.º e [anexo2] art. 19 § 1.º (vigor 1900-01-01). Exhumation from a
perpetual grave for a new inhumation: after 5 years and only if the previous inhumations used coffins suited to
temporary inhumation. -/
def perpetualExhumeForNew (inhumation now : Date) (previousTemporaryCoffins : Bool) : Bool :=
  atLeastYears inhumation inhumationPeriodYears now && previousTemporaryCoffins

/-- Facts for the second lead/zinc burial (19 § 2.º). -/
structure SecondBurialFacts where
  /-- 1.: before, only coffins suited to temporary inhumation were used. -/
  onlyTemporaryBefore : Bool
  /-- the bones found were removed to an ossuary -/
  bonesToOssuary : Bool
  /-- the bones stayed buried below the first coffin -/
  bonesBelowFirst : Bool
  /-- depth of the first lead/zinc coffin, centimetres -/
  firstCoffinDepthCm : Nat
  adult : Bool

/-- Source: Decreto 48770/1968 [anexo] art. 19 § 2.º e [anexo2] art. 19 § 2.º (vigor 1900-01-01). Two burials in lead
or zinc coffins are allowed when condition 1 and condition 2 hold. Reading N (`depthQualifiesBoth = false`): the
depth beyond the art. 14 limit qualifies only the "bones below the first coffin" alternative; other reading: both. -/
def twoLeadZincBurialsAllowed (depthQualifiesBoth : Bool) (f : SecondBurialFacts) : Bool :=
  let deep := decide (minDepthCm f.adult < f.firstCoffinDepthCm)
  f.onlyTemporaryBefore &&
    (if depthQualifiesBoth then (f.bonesToOssuary || f.bonesBelowFirst) && deep
     else f.bonesToOssuary || (f.bonesBelowFirst && deep))

/-- The two readings of 19 § 2.º 2 differ exactly when the bones went to the ossuary and the first coffin is not
deeper than the art. 14 minimum. -/
theorem art19_readings_differ (f : SecondBurialFacts) :
    twoLeadZincBurialsAllowed false f ≠ twoLeadZincBurialsAllowed true f ↔
      (f.onlyTemporaryBefore = true ∧ f.bonesToOssuary = true ∧
        ¬ minDepthCm f.adult < f.firstCoffinDepthCm) := by
  cases f with
  | mk t o b d a =>
    simp only [twoLeadZincBurialsAllowed]
    by_cases h : minDepthCm a < d <;> cases t <;> cases o <;> cases b <;> simp [h]

/-! ## Article 22: ban on opening graves -/

/-- Source: Decreto 48770/1968 [anexo] art. 22 e [anexo2] art. 22 (vigor 1900-01-01). No grave may be opened before
the legal 5-year period, except under a judicial warrant or, for perpetual graves, for the second burial of
19 § 2.º. -/
def mayOpenGrave (inhumation now : Date) (judicialWarrant : Bool) (kind : GraveKind)
    (secondBurialOfArt19 : Bool) : Bool :=
  atLeastYears inhumation inhumationPeriodYears now || judicialWarrant ||
    (kind == .perpetual && secondBurialOfArt19)

/-! ## Article 23: exhumation -/

/-- Source: Decreto 48770/1968 [anexo] art. 23 e [anexo2] art. 23 (vigor 1900-01-01). Exhumation may take place once
5 years have passed since the inhumation. -/
def exhumationAllowed (inhumation now : Date) : Bool := atLeastYears inhumation inhumationPeriodYears now

/-- Whatever art. 23 or 19 § 1.º allows, art. 22 does not forbid. -/
theorem art22_allows_art23 (i t : Date) (w : Bool) (k : GraveKind) (s p : Bool) :
    (exhumationAllowed i t = true → mayOpenGrave i t w k s = true) ∧
    (perpetualExhumeForNew i t p = true → mayOpenGrave i t w k s = true) := by
  constructor <;> intro h <;> simp_all [exhumationAllowed, perpetualExhumeForNew, mayOpenGrave]

inductive BonesFate | agreedWithInterested | abandonedToOssuaryOrDeeper | pending
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo] art. 23 §§ 1.º-2.º e [anexo2] art. 23 §§ 1.º-2.º (vigor 1900-01-01). After
the notices, the interested parties have `noticeDays` (blank in the model) to agree on the date and the fate of the
bones; if the period runs out with no step taken, the exhumation is carried out and the bones are deemed abandoned
(ossuary, or reburial in the same grave deeper than the art. 14 depths). -/
def bonesFate (noticeDays : Nat) (noticeDate today : Date) (interestedActed : Bool) : BonesFate :=
  if interestedActed then .agreedWithInterested
  else if passaFim (noticeDate.addDays noticeDays) < today then .abandonedToOssuaryOrDeeper
  else .pending

/-- Ten days of notice from 26 February 2026 end on Sunday, 8 March: on the 9th nothing is abandoned
yet. -/
example : [9, 10].map (fun d => bonesFate 10 ⟨2026, 2, 26⟩ ⟨2026, 3, d⟩ false) =
    [.pending, .abandonedToOssuaryOrDeeper] := by
  decide +kernel

/-- Source: Decreto 48770/1968 [anexo] art. 23 § 2.º e [anexo2] art. 23 § 2.º (vigor 1900-01-01). Reburial of
abandoned bones in the same grave must be deeper than the art. 14 depth. -/
def abandonedBonesReburialOk (adult : Bool) (depthCm : Nat) : Bool := decide (minDepthCm adult < depthCm)

/-! ## Article 24: soft parts not consumed -/

/-- Source: Decreto 48770/1968 [anexo] art. 24 e [anexo2] art. 24 (vigor 1900-01-01). If the soft parts are not
consumed at exhumation, the corpse is re-covered at once for a further 5 years; the next attempt is allowed only
when 5 years have passed since the failed exhumation. -/
def nextExhumationAllowed (failedExhumation now : Date) : Bool :=
  atLeastYears failedExhumation inhumationPeriodYears now

/-- Source: Decreto 48770/1968 [anexo] art. 24 e [anexo2] art. 24 (vigor 1900-01-01). No new burial in the grave
until the soft parts are fully consumed. -/
def newBurialAfterExhumation (softPartsConsumed : Bool) : Bool := softPartsConsumed

/-! ## Article 27: trasladação -/

/-- Source: Decreto 48770/1968 [anexo] art. 27 (vigor 1900-01-01). A trasladação is the removal elsewhere of remains
already inhumed, or of a corpse not yet inhumed to a cemetery of a locality other than that of death. -/
def isTrasladacao (alreadyInhumed movedElsewhere toOtherLocalityThanDeath : Bool) : Bool :=
  if alreadyInhumed then movedElsewhere else toOtherLocalityThanDeath

/-- Source: Decreto 48770/1968 [anexo] art. 27 § único (vigor 1900-01-01). Before 5 years from inhumation, inhumed
remains may be moved only if in lead or zinc coffins duly protected. -/
def trasladacaoInhumedAllowed (inhumation now : Date) (coffin : CoffinMaterial) (sealed : Bool) : Bool :=
  atLeastYears inhumation inhumationPeriodYears now || ((coffin == .lead || coffin == .zinc) && sealed)

theorem early_trasladacao_never_in_wood (i t : Date) (p : Bool)
    (h : atLeastYears i inhumationPeriodYears t = false) :
    trasladacaoInhumedAllowed i t .wood p = false := by
  simp [trasladacaoInhumedAllowed, h]

/-! ## Article 29: who may request a trasladação -/

structure Family where
  spouseAlive : Bool
  /-- descendants of age or emancipated -/
  adultDescendants : Nat
  deriving Repr

inductive Requester
  | spouse
  /-- a group of `n` adult or emancipated descendants -/
  | descendants (n : Nat)
  | nearestRelative
  /-- the executor, acting on a testamentary provision (`true`) or not -/
  | executor (testamentaryProvision : Bool)

/-- Source: Decreto 48770/1968 [anexo] art. 29 § único (vigor 1900-01-01). Standing to request a trasladação: the
surviving spouse; failing that, a majority of the adult or emancipated descendants; failing all, the nearest relative;
and the executor in fulfilment of a testamentary provision. -/
def hasStanding (f : Family) : Requester → Bool
  | .spouse => f.spouseAlive
  | .descendants n => !f.spouseAlive && decide (n ≤ f.adultDescendants) && decide (f.adultDescendants < 2 * n)
  | .nearestRelative => !f.spouseAlive && f.adultDescendants == 0
  | .executor p => p

/-- Source: Decreto 48770/1968 [anexo] art. 29 (vigor 1900-01-01). The trasladação is made only with the
authorization of the competent police authority, on request of someone with standing. -/
def trasladacaoMayProceed (f : Family) (r : Requester) (policeAuthorization : Bool) : Bool :=
  hasStanding f r && policeAuthorization

/-- An even split of the descendants (no spouse) leaves no descendant group and no relative with standing. -/
theorem art29_tie_blocks (k : Nat) (hk : 0 < k) :
    hasStanding ⟨false, 2 * k⟩ (.descendants k) = false ∧
    hasStanding ⟨false, 2 * k⟩ .nearestRelative = false := by
  constructor
  · simp [hasStanding]
  · simp [hasStanding]; omega

/-! ## Article 31: no alvará -/

/-- Source: Decreto 48770/1968 [anexo] art. 31 (vigor 1900-01-01). No alvará is needed for moving corpses dead less
than 48 hours to a cemetery of the same concelho, nor for transfers of grave inside the municipal cemetery (named in
the blank "..."). -/
def alvaraNeeded (hoursSinceDeath : Nat) (sameConcelho transferWithinMunicipalCemetery : Bool) : Bool :=
  !((decide (hoursSinceDeath < 48) && sameConcelho) || transferWithinMunicipalCemetery)

/-! ## Article 35: concession fee deadlines -/

/-- Source: Decreto 48770/1968 [anexo] art. 35 (vigor 1900-01-01). The concession fee is paid within `deadlineDays`
(blank in the model) from the choice and demarcation of the plot, the end passed from a Sunday or
holiday; collection requires the sisa receipt. -/
def feePaidInTime (deadlineDays : Nat) (choiceDate paymentDate : Date) (sisaReceipt : Bool) : Bool :=
  decide (paymentDate ≤ passaFim (choiceDate.addDays deadlineDays)) && sisaReceipt

/-- Ten days from 26 February 2026 end on Sunday, 8 March: a payment of the 9th is in time. -/
example : feePaidInTime 10 ⟨2026, 2, 26⟩ ⟨2026, 3, 9⟩ true = true := by decide +kernel

/-- Source: Decreto 48770/1968 [anexo] art. 35 § 1.º (vigor 1900-01-01). Inhumation in a perpetual grave before the
concession is requested: allowed only after depositing the fee amount; the request, with the sisa document, must
follow within 8 days of the inhumation. -/
def earlyInhumationAllowed (feeDeposited : Bool) : Bool := feeDeposited

/-- Source: Decreto 48770/1968 [anexo] art. 35 § 1.º (vigor 1900-01-01). The request after an early inhumation is in
time if filed, with the sisa document, within 8 days following the inhumation, the end passed from a
Sunday or holiday. -/
def earlyRequestInTime (inhumation request : Date) (sisaDocument : Bool) : Bool :=
  decide (request ≤ passaFim (inhumation.addDays 8)) && sisaDocument

/-- The eight days from 28 February 2026 end on Sunday, 8 March, and pass to the 9th. -/
example : [9, 10].map (fun d => earlyRequestInTime ⟨2026, 2, 28⟩ ⟨2026, 3, d⟩ true) =
    [true, false] := by
  decide +kernel

structure DeadlineSanction where
  amountsForfeited : Bool
  art34ActsLapse : Bool
  earlyInhumationTreatedAsTemporary : Bool
  deriving DecidableEq, Repr

/-- Source: Decreto 48770/1968 [anexo] art. 35 § 2.º (vigor 1900-01-01). Missing either deadline forfeits the sums
paid or deposited, makes the art. 34 acts lapse, and the early inhumation follows the temporary-grave regime. -/
def sanction (deadlineMet earlyInhumation : Bool) : DeadlineSanction :=
  if deadlineMet then ⟨false, false, false⟩ else ⟨true, true, earlyInhumation⟩

/-! ## Articles 42-43: abandoned jazigos -/

/-- Source: Decreto 48770/1968 [anexo] art. 42 § 1.º (vigor 1900-01-01). The idle period starts at the later of the
last inhumation and the most recent conservation or improvement works. -/
def idleStart (lastInhumation lastWorks : Date) : Date := laterOf lastInhumation lastWorks

structure JazigoFacts where
  concessionairesUnknownOrAbsent : Bool
  lastInhumation : Date
  lastWorks : Date
  /-- other acts of the owners or a civil-law interruption of prescription -/
  interrupted : Bool
  /-- date of the citation by edicts -/
  citation : Date
  claimedWithin60Days : Bool

/-- Source: Decreto 48770/1968 [anexo] art. 42 (vigor 1900-01-01). A jazigo is deemed abandoned (and may be declared
prescribed) when its concessionaires are unknown or of uncertain residence, have not exercised their rights for more
than 10 years (from `idleStart`, unless interrupted), and have not claimed it within 60 days of the
citation, the end of the 60 days passed from a Sunday or holiday. -/
def abandoned (j : JazigoFacts) (today : Date) : Bool :=
  j.concessionairesUnknownOrAbsent && !j.interrupted &&
    moreThanYears (idleStart j.lastInhumation j.lastWorks) 10 j.citation &&
    !j.claimedWithin60Days && decide (ccEnd calendario j.citation.toDays 60 < today.toDays)

/-- Source: Decreto 48770/1968 [anexo] art. 43 (vigor 1900-01-01). After the 60 days of art. 42, and following a
deliberation of the Câmara Municipal, the president declares the prescription of the jazigo. -/
def mayDeclarePrescription (j : JazigoFacts) (today : Date) (chamberDeliberation : Bool) : Bool :=
  abandoned j today && chamberDeliberation

/-- Cited on 7 January 2026, the sixty days end on Sunday, 8 March: Monday the 9th is still theirs.
-/
example : [9, 10].map (fun d => mayDeclarePrescription
    ⟨true, ⟨2000, 1, 1⟩, ⟨2000, 1, 1⟩, false, ⟨2026, 1, 7⟩, false⟩ ⟨2026, 3, d⟩ true) =
      [false, true] := by
  decide +kernel

/-! ## Article 51: chapel jazigos -/

/-- Source: Decreto 48770/1968 [anexo] art. 51 (vigor 1900-01-01). Chapel jazigos measure at least 1,50 m of front
and 2,30 m of depth (centimetres). -/
def chapelJazigoOk (frontCm depthCm : Nat) : Bool := decide (150 ≤ frontCm) && decide (230 ≤ depthCm)

/-! ## Article 53: conservation works -/

/-- Source: Decreto 48770/1968 [anexo] art. 53 e § 3.º (vigor 1900-01-01). Conservation works are due at least every
8 years (plus any extension granted by the Câmara under § 3.º), or whenever circumstances require. -/
def worksDue (lastWorks today : Date) (extensionYears : Nat) (circumstancesRequire : Bool) : Bool :=
  moreThanYears lastWorks (8 + extensionYears) today || circumstancesRequire

/-- Source: Decreto 48770/1968 [anexo] art. 53 § 2.º (vigor 1900-01-01). The Câmara may order the works directly, at
the concessionaires' expense, in case of urgency or when the § 1.º deadline was not met. -/
def chamberMayOrderWorks (urgency deadlinePassed worksDone : Bool) : Bool :=
  urgency || (deadlinePassed && !worksDone)

/-- Source: Decreto 48770/1968 [anexo] art. 53 § 2.º (vigor 1900-01-01). With several concessionaires each is jointly
and severally liable: the Câmara may claim the whole cost from any one of them. -/
def claimableFromEach (totalCost : Cents) (_concessionaires : Nat) : Cents := totalCost

/-- Source: Decreto 48770/1968 [anexo] art. 53 § 4.º (vigor 1900-01-01). Lack or ignorance of the § 1.º notice can be
invoked only by a concessionaire who has given a current address to the Câmara or the cemetery services. -/
def noticeDefenceAdmissible (addressGiven noticeNotReceived : Bool) : Bool := addressGiven && noticeNotReceived

/-- Keeping to the 8-year conservation cycle (no extension) excludes the 10 idle years of art. 42. -/
theorem art53_compliance_blocks_art42 (j : JazigoFacts) (today : Date)
    (hc : worksDue j.lastWorks j.citation 0 false = false) : abandoned j today = false := by
  simp only [worksDue, moreThanYears, Bool.or_false, decide_eq_false_iff_not, lt_key] at hc
  simp only [abandoned, moreThanYears, idleStart, laterOf, le_key, lt_key]
  have : ¬ (addYears (if j.lastInhumation.key ≤ j.lastWorks.key then j.lastWorks else j.lastInhumation)
      10).key < j.citation.key := by
    split <;> rename_i h <;> simp only [addYears, Date.key] at * <;> omega
  simp [this]

end Law.Acts.Decreto_48770_1968.P013
