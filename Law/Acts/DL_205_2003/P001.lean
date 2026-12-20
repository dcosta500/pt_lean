import Law.Common

/-!
# Decreto-Lei 205/2003 (materiais florestais de reprodução, MFR), batch 001

## Articles formalized
art. 8 (producer of base material: protected varieties, obligations, 30-day communication, licensing exemption),
art. 25 (import requirements, five-year retention, five-day declaration), art. 27 (supplier licence: conditions,
dispensation, five-year validity and renewal, revocation), art. 30 (supplier obligations, 15-day deadlines),
art. 34 (harvest notice 10 days ahead, harvest declaration, when the main certificate may issue), art. 42
(contra-ordenações: the coima frames), art. 43 (accessory sanctions, two-year cap), art. 44 (competences, five-day
remittance of autos), art. 45 (split of the proceeds of coimas), art. 49 (pre-2003 stock), art. 52 (Regiões
Autónomas, revenue), art. 56 (entry into force).

## Modelling choices and readings
* Money is `Law.Cents`. Time limits "no prazo de N dias a contar de X" are read as calendar days, the event
  being on day 0 and the act being timely when it falls on day 0 .. N (no weekend or holiday extension; the DL says
  nothing on this). "Antecedência mínima de N dias" is read as at least N calendar days between the two dates.
* Judgment facts ("recomendações técnicas", "condições de fácil acesso", "razões de ordem técnica", whether the
  organismo oficial "entender necessário" a control action) are Bool inputs.
* Art. 27 n.º 8: validity of 5 years is read as ending on the same day and month five years later (inclusive).
* Art. 42 n.º 2: the frames are encoded as lists (a letter can appear in more than one group of n.º 2).
  The text "q) s)" (comma missing) is read as q) and s). Amounts are in cents. Art. 42 n.º 4 ("especialmente
  atenuada") does not state the attenuation, so it is a parameter. Art. 42 n.º 3 (negligence) is `negligencePunishable`.
* Art. 45: "reverte" is read as a split of the amount actually collected, in percent (milli-percent, `Law.Rate`);
  the share of a revoked alínea b) is not redistributed (the three remaining shares already sum to 100 %).
* Art. 52 n.º 1: "para as quais revertem as receitas das taxas e coimas" is read as the whole proceeds of coimas
  applied in the Regiões Autónomas going to the regional administration, displacing art. 45 (lex specialis).
  A narrower reading (only the State share goes to the Region) is not encoded.
* Art. 43 n.º 2: "dois anos" is 24 months.
* Art. 49 n.º 1: "esgotarem as existências" is the `stockRemains` input.

## Findings
* `art42_n2_no_frame_for_ff_gg`: art. 42 n.º 1 ff) and gg) are contra-ordenações, but none of the
  four groups of n.º 2 a)-d) lists them, so n.º 2 itself gives no frame for them. The gap is filled
  by n.º 5, which applies DL 433/82 subsidiarily: art. 17 gives the default frame, «o montante
  mínimo da coima aplicável às pessoas singulares é de (euro) 3,74 e o máximo de (euro) 3740,98»
  (n.º 1) and «o montante máximo da coima aplicável às pessoas colectivas é de (euro) 44891,81» (n.º
  2). We do not model that regime, so the omission from n.º 2 is what the theorem shows.
* `art42_n2_overlap_i_j`: alínea i) is in n.º 2 b) and d), alínea j) in n.º 2 a) and c): two different frames each
  (`overlap_frames_differ_only_in_minimum` shows the maxima coincide and the minima differ). Depends on no reading:
  the letters are literally listed twice. Also, "a) ... quanto à infração prevista na alínea j)" is listed alone, so
  a) applies only to j).

## Left out
Art. 8 n.º 1 (freedom of use is a permission with no condition), art. 25 n.º 1 and n.º 2 are encoded but the
Decision 2015/321 species list is an input; art. 27 n.º 3, 4, 7, 9, 10, 12 (procedure, publication, data
protection); art. 34 n.º 2-4 content of declarations is only checked for completeness, visits (n.º 4) and n.º 9, 10
are not encoded.
-/

namespace Law.Acts.DL_205_2003.P001

open Law

set_option linter.constructorNameAsVariable false

/-- Calendar-day deadline: `event` falls on day 0 .. `n` counted from `start`. -/
def withinDaysAfter (start event : Date) (n : Nat) : Bool :=
  decide (start.toDays ≤ event.toDays) && decide (event.toDays ≤ start.toDays + n)

/-- At least `n` calendar days between `earlier` and `later`. -/
def atLeastDaysBefore (earlier later : Date) (n : Nat) : Bool :=
  decide (earlier.toDays + n ≤ later.toDays)

/-! ## Art. 8 -/

/-- Facts about a producer of base material. -/
structure ProducerFacts where
  /-- a) keeps the area easily accessible for harvesting MFR -/
  accessKept : Bool
  /-- b) carries out the silvicultural operations needed -/
  silviculture : Bool
  /-- c) follows the technical recommendations communicated by the official body -/
  recommendationsFollowed : Bool
  /-- e) complies with the rules of the diploma on the use of base material -/
  rulesObserved : Bool

/-- Source: DL 205/2003 [decreto] art. 8 n.º 3 a), b), c), e) (vigor 2019-01-22). Producer duties a), b), c), e) all met. -/
def producerDutiesMet (p : ProducerFacts) : Bool :=
  p.accessKept && p.silviculture && p.recommendationsFollowed && p.rulesObserved

/-- Source: DL 205/2003 [decreto] art. 8 n.º 3 d) (vigor 2019-01-22). Change to approved base material or RNMB data
must be communicated within 30 days of the fact. -/
def producerChangeCommunicatedOnTime (fact communication : Date) : Bool :=
  withinDaysAfter fact communication 30

/-- Source: DL 205/2003 [decreto] art. 8 n.º 2 (vigor 2019-01-22). Material of a protected variety registered at
UPOV/ICVV/CENARVE may be produced only by suppliers shown to be authorised by the breeder or representative. -/
def mayProduceVariety (registeredProtected authorisedByBreeder : Bool) : Bool :=
  !registeredProtected || authorisedByBreeder

/-- Source: DL 205/2003 [decreto] art. 8 n.º 4 (vigor 2019-01-22). Producers who only sell for harvest by a third party
are exempt from the chapter IV licence. -/
def producerNeedsLicence (onlySellsForThirdPartyHarvest : Bool) : Bool :=
  !onlySellsForThirdPartyHarvest

/-! ## Art. 25 -/

/-- Source: DL 205/2003 [decreto] art. 25 n.º 1, 2 (vigor 2019-01-22). Import from a third country is allowed only with a
Council equivalence decision or, absent one, a ministerial authorisation for a category/species covered by
Decisão de Execução (UE) 2015/321. -/
def importAllowed (councilDecision : Bool) (ministerAuthorised coveredBy2015_321 : Bool) : Bool :=
  councilDecision || (ministerAuthorised && coveredBy2015_321)

/-- Source: DL 205/2003 [decreto] art. 25 n.º 3 (vigor 2019-01-22). Imports under n.º 2 need the principal or official
certificate plus documentary proof (input), kept by the importing supplier for five years. -/
def importDocsOk (viaN2 : Bool) (certificateOrOfficialCert docsOfOrigin : Bool) : Bool :=
  !viaN2 || (certificateOrOfficialCert && docsOfOrigin)

/-- Source: DL 205/2003 [decreto] art. 25 n.º 3 (vigor 2019-01-22). Records still must be kept: now is at most five
years after the import date. -/
def importDocsMustBeKept (importDate now : Date) : Bool :=
  decide (now.toDays ≤ (Date.mk (importDate.y + 5) importDate.m importDate.d).toDays)

/-- Source: DL 205/2003 [decreto] art. 25 n.º 4 (vigor 2019-01-22). Every import is declared to the official body within
five days of the material entering national territory. -/
def importDeclaredOnTime (entry declaration : Date) : Bool :=
  withinDaysAfter entry declaration 5

/-! ## Art. 27 -/

/-- Source: DL 205/2003 [decreto] art. 27 n.º 1 (vigor 2019-01-22). Producing, importing or marketing MFR is allowed
only to validly licensed suppliers. -/
def mayOperateAsSupplier (validlyLicensed : Bool) : Bool := validlyLicensed

/-- Source: DL 205/2003 [decreto] art. 27 n.º 2 (vigor 2019-01-22). MFR for export or re-export must travel with an
official document proving the destination. -/
def exportCirculationOk (forExport : Bool) (hasOfficialDestinationDoc : Bool) : Bool :=
  !forExport || hasOfficialDestinationDoc

/-- Facts for the licence conditions of art. 27 n.º 5. -/
structure LicenceFacts where
  /-- interdicted from the activity, or licence suspended, by any EU member-state authority -/
  barred : Bool
  /-- b) premises for reception, processing, packaging and storage, identified and isolated -/
  premises : Bool
  /-- c) machinery and equipment (own or contracted) -/
  equipment : Bool
  /-- d) technical manager qualified in forestry sciences -/
  qualifiedManager : Bool
  /-- d) alternatively, a person with experience in MFR production, in years -/
  experienceYears : Nat

/-- Source: DL 205/2003 [decreto] art. 27 n.º 5 d) (vigor 2019-01-22). Technical manager: qualified, or a person with
at least five years of MFR production experience. -/
def technicalManagerOk (f : LicenceFacts) : Bool :=
  f.qualifiedManager || decide (5 ≤ f.experienceYears)

/-- Which of the conditions b), c), d) are waived by the official body (n.º 6). -/
structure Dispensation where
  premises : Bool
  equipment : Bool
  manager : Bool

/-- No dispensation. -/
def Dispensation.none : Dispensation := ⟨false, false, false⟩

/-- Source: DL 205/2003 [decreto] art. 27 n.º 6 (vigor 2019-01-22). The official body may waive, wholly or partly,
conditions b) to d) only for suppliers who merely trade or deliver MFR, and only if there is no technical reason to
doubt compliance with the minimum requirements. -/
def dispensationAllowed (d : Dispensation) (onlyTradesOrDelivers technicalReasonsAgainst : Bool) : Bool :=
  (!(d.premises || d.equipment || d.manager)) || (onlyTradesOrDelivers && !technicalReasonsAgainst)

/-- Source: DL 205/2003 [decreto] art. 27 n.º 5 a)-d) (vigor 2019-01-22). Conditions for granting or renewing the
licence, with conditions b) to d) waived where a dispensation (n.º 6) applies. -/
def licenceConditionsMet (f : LicenceFacts) (d : Dispensation) : Bool :=
  !f.barred && (d.premises || f.premises) && (d.equipment || f.equipment) && (d.manager || technicalManagerOk f)

/-- Source: DL 205/2003 [decreto] art. 27 n.º 8 (vigor 2019-01-22). A licence lasts five years: last day of validity. -/
def licenceLastDay (issue : Date) : Date := ⟨issue.y + 5, issue.m, issue.d⟩

/-- Source: DL 205/2003 [decreto] art. 27 n.º 8 (vigor 2019-01-22). The licence is valid on `day` from issue to the same
day five years later. -/
def licenceValidOn (issue day : Date) : Bool :=
  decide (issue.toDays ≤ day.toDays) && decide (day.toDays ≤ (licenceLastDay issue).toDays)

/-- Source: DL 205/2003 [decreto] art. 27 n.º 8 (vigor 2019-01-22). Renewal request at least 30 days before the end of
the term, and no later than it. -/
def renewalRequestOnTime (expiry request : Date) : Bool :=
  atLeastDaysBefore request expiry 30

/-- Source: DL 205/2003 [decreto] art. 27 n.º 7 (vigor 2019-01-22). A dispensation may be revoked when the conditions
that grounded it have changed. -/
def dispensationRevocable (groundsChanged : Bool) : Bool := groundsChanged

/-- Source: DL 205/2003 [decreto] art. 27 n.º 11 (vigor 2019-01-22). Revocation conditions: the n.º 5 conditions are not
met, or art. 30 is not complied with. -/
def licenceRevocable (conditionsMet : Bool) (art30Complied : Bool) : Bool :=
  !conditionsMet || !art30Complied

/-! ## Art. 30 -/

/-- The supplier obligations of art. 30 n.º 1 (letters as in the text; there is no k)) and n.º 2. -/
inductive Duty30
  | a | b | c | d | e | f | g | h | i | j | l | n2
  deriving DecidableEq, Repr

def Duty30.all : List Duty30 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .n2]

/-- Source: DL 205/2003 [decreto] art. 30 n.º 1 i) (vigor 2019-01-22). Subsequent changes to the licensed activity or
the MFR are communicated within 15 days of occurring. -/
def changeCommunicatedOnTime (fact communication : Date) : Bool :=
  withinDaysAfter fact communication 15

/-- Source: DL 205/2003 [decreto] art. 30 n.º 2 (vigor 2019-01-22). A copy of the supplier document for MFR traded with
other member states is sent within 15 days of receipt or dispatch. -/
def supplierDocCopySentOnTime (receiptOrDispatch sent : Date) : Bool :=
  withinDaysAfter receiptOrDispatch sent 15

/-- Source: DL 205/2003 [decreto] art. 30 n.º 1 d) (vigor 2019-01-22). The supplier keeps a copy of the supplier
document through the two campaigns following the one of issue (campaigns numbered consecutively). -/
def supplierDocCopyMustBeKept (issueCampaign nowCampaign : Nat) : Bool :=
  decide (nowCampaign ≤ issueCampaign + 2)

/-! ## Art. 34 -/

/-- Source: DL 205/2003 [decreto] art. 34 n.º 1 (vigor 2019-01-22). Harvest intention notified at least 10 days before
the start of the harvest. -/
def harvestNoticeOnTime (notice harvestStart : Date) : Bool :=
  atLeastDaysBefore notice harvestStart 10

/-- Content of a harvest declaration (n.º 3). -/
structure HarvestDeclaration where
  identification : Bool
  characteristics : Bool
  quantity : Bool
  destination : Bool
  copyKept : Bool

/-- Source: DL 205/2003 [decreto] art. 34 n.º 2, 3 (vigor 2019-01-22). Harvest declaration sent after harvest, carrying
identification, characteristics, quantity and destination, a copy being kept by the supplier. -/
def harvestDeclarationComplete (h : HarvestDeclaration) (sent : Bool) : Bool :=
  sent && h.identification && h.characteristics && h.quantity && h.destination && h.copyKept

/-- The three situations of seed units in art. 34. -/
inductive SeedCase
  | noProcessing
  | needsProcessing
  | soldBeforeProcessing
  deriving DecidableEq, Repr

/-- Source: DL 205/2003 [decreto] art. 34 n.º 5, 7, 8 (vigor 2019-01-22). When the principal certificate is issued:
without processing, after the harvest declaration unless the official body finds control necessary; needing
processing, after the processing declaration, same exception; sold before processing, after the harvest
declaration (no control exception). -/
def mainCertificateMayIssue (c : SeedCase) (harvestDeclReceived processingDeclReceived controlNeeded : Bool) : Bool :=
  match c with
  | .noProcessing => harvestDeclReceived && !controlNeeded
  | .needsProcessing => processingDeclReceived && !controlNeeded
  | .soldBeforeProcessing => harvestDeclReceived

/-- Source: DL 205/2003 [decreto] art. 34 n.º 6 (vigor 2019-01-22). Seed units needing processing may be taken to the
processing site without a certificate, with an authenticated copy of the harvest declaration, and their entry must be
recorded by document number and date of receipt. -/
def transportForProcessingOk (hasAuthenticatedCopy entryRecorded : Bool) : Bool :=
  hasAuthenticatedCopy && entryRecorded

/-! ## Art. 42 -/

/-- The contra-ordenações of art. 42 n.º 1 (letters as in the text; revoked hh)-mm) omitted). -/
inductive Infraction
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | v | x | z
  | aa | bb | cc | dd | ee | ff | gg
  deriving DecidableEq, Repr

def Infraction.all : List Infraction :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q, .r, .s, .t, .u, .v, .x, .z,
   .aa, .bb, .cc, .dd, .ee, .ff, .gg]

inductive Offender
  | natural
  | legal
  deriving DecidableEq, Repr

/-- Minimum and maximum coima in cents, for a natural and for a legal person. -/
structure Frame where
  minNatural : Cents
  maxNatural : Cents
  minLegal : Cents
  maxLegal : Cents
  deriving DecidableEq, Repr

/-- n.º 2 a): 125,00 to 3700,00 or 500,00 to 44891,81. -/
def frameA : Frame := ⟨12500, 370000, 50000, 4489181⟩
/-- n.º 2 b): 250,00 to 3700,00 or 1000,00 to 44891,81. -/
def frameB : Frame := ⟨25000, 370000, 100000, 4489181⟩
/-- n.º 2 c): 500,00 to 3700,00 or 2500,00 to 44891,81. -/
def frameC : Frame := ⟨50000, 370000, 250000, 4489181⟩
/-- n.º 2 d): 1000,00 to 3700,00 or 4500,00 to 44891,81. -/
def frameD : Frame := ⟨100000, 370000, 450000, 4489181⟩

/-- Source: DL 205/2003 [decreto] art. 42 n.º 2 a), b), c), d) (vigor 2019-01-22). The coima frames listed for each
infraction, exactly as the groups of n.º 2 list the letters (so a letter may have none, one or two frames). -/
def frames : Infraction → List Frame
  | .j => [frameA, frameC]
  | .b | .o | .p | .r | .t | .u | .z => [frameB]
  | .i => [frameB, frameD]
  | .d | .f | .h | .l | .n | .v | .cc | .ee => [frameC]
  | .a | .c | .e | .g | .m | .q | .s | .x | .aa | .bb | .dd => [frameD]
  | .ff | .gg => []

/-- Source: DL 205/2003 [decreto] art. 42 n.º 2 (vigor 2019-01-22). The coima `amount` lies in frame `f` for the
offender. -/
def inFrame (f : Frame) (o : Offender) (amount : Cents) : Bool :=
  match o with
  | .natural => decide (f.minNatural ≤ amount) && decide (amount ≤ f.maxNatural)
  | .legal => decide (f.minLegal ≤ amount) && decide (amount ≤ f.maxLegal)

/-- Source: DL 205/2003 [decreto] art. 42 n.º 2 (vigor 2019-01-22). A coima is lawful for the infraction if it falls
within some frame listed for it (the generous reading where a letter has two frames). -/
def coimaLawful (x : Infraction) (o : Offender) (amount : Cents) : Bool :=
  (frames x).any (fun f => inFrame f o amount)

/-- Source: DL 205/2003 [decreto] art. 42 n.º 3 (vigor 2019-01-22). Negligence is always punishable. -/
def negligencePunishable (_negligent : Bool) : Bool := true

/-- Source: DL 205/2003 [decreto] art. 42 n.º 4 (vigor 2019-01-22). An attempt is punished with the frame of the
consummated infraction, specially attenuated (`attenuate` is not fixed by this article). -/
def attemptFrame (attenuate : Frame → Frame) (attempt : Bool) (f : Frame) : Frame :=
  if attempt then attenuate f else f

/-- The duty of art. 30 and the infraction of art. 42 n.º 1 u) or v) that punishes it. -/
def Duty30.sanction : Duty30 → Infraction
  | .a | .c | .d | .e | .f | .g | .j | .l | .n2 => .u
  | .b | .h | .i => .v

/-- Source: DL 205/2003 [decreto] art. 42 n.º 1 u), v) (vigor 2019-01-22). Non-compliance with art. 30 is punished by u)
(a, c, d, e, f, g, j, l of n.º 1 and n.º 2) or v) (b, h, i of n.º 1); the Duty30 type maps each duty to one. -/
def duty30Infraction (d : Duty30) : Infraction := d.sanction

/-- Infractions with an unambiguous frame in n.º 2. -/
def hasUniqueFrame (x : Infraction) : Bool := (frames x).length == 1

/-- Findings: ff) and gg) are listed in n.º 1 but in no group of n.º 2; the default frame is that of
DL 433/82, art. 17 (n.º 5), which is not modelled. -/
theorem art42_n2_no_frame_for_ff_gg :
    frames .ff = [] ∧ frames .gg = [] ∧
    ∀ x ∈ Infraction.all, frames x = [] → x = .ff ∨ x = .gg := by
  refine ⟨rfl, rfl, ?_⟩
  decide

/-- Finding: i) and j) are listed in two groups, and they are the only ones. -/
theorem art42_n2_overlap_i_j :
    ∀ x ∈ Infraction.all, 2 ≤ (frames x).length ↔ (x = .i ∨ x = .j) := by
  decide

/-- The two frames of an overlapped letter never differ in the maxima, only in the minima: the doubt is what the
floor is. -/
theorem overlap_frames_differ_only_in_minimum :
    ∀ x ∈ Infraction.all, 2 ≤ (frames x).length →
      ∀ f ∈ frames x, ∀ g ∈ frames x,
        f.maxNatural = g.maxNatural ∧ f.maxLegal = g.maxLegal := by
  decide

/-- A coima that is lawful on the lenient reading of i) but not on the strict one. -/
theorem i_amount_depends_on_reading :
    ∃ amount, inFrame frameB .natural amount = true ∧ inFrame frameD .natural amount = false := by
  exact ⟨25000, by decide⟩

/-- Every frame is well formed and legal persons pay at least as much as natural persons. -/
theorem frames_wellformed :
    ∀ x ∈ Infraction.all, ∀ f ∈ frames x,
      f.minNatural ≤ f.maxNatural ∧ f.minLegal ≤ f.maxLegal ∧ f.minNatural ≤ f.minLegal := by
  decide

/-- All the frames of art. 42 n.º 2 share the same maxima (3700 / 44891,81), so the maximum coima does not depend on
the infraction. -/
theorem frames_same_maxima :
    ∀ x ∈ Infraction.all, ∀ f ∈ frames x, f.maxNatural = 370000 ∧ f.maxLegal = 4489181 := by
  decide

/-- Every breach of an art. 30 duty falls under an infraction that has exactly one frame, so art. 30 is fully
covered by n.º 2 (unlike ff) and gg)). -/
theorem art30_all_sanctioned :
    ∀ d ∈ Duty30.all, hasUniqueFrame d.sanction = true := by
  decide

/-! ## Art. 43 -/

inductive AccessorySanction
  | suspendLicence
  | banActivity
  | closePremises
  | denyBenefits
  | denyPublicTenders
  | forfeiture
  deriving DecidableEq, Repr

/-- Source: DL 205/2003 [decreto] art. 43 n.º 2 (vigor 2019-01-22). Sanctions a) to e) last at most two years (24
months); forfeiture f) has no duration. -/
def accessoryDurationOk (s : AccessorySanction) (months : Nat) : Bool :=
  match s with
  | .forfeiture => true
  | _ => decide (months ≤ 24)

/-- Source: DL 205/2003 [decreto] art. 43 n.º 1 f) (vigor 2019-01-22). Forfeiture of the goods or proceeds applies
unless the owners contributed in no way to the infraction. -/
def forfeitureApplies (ownerContributed : Bool) : Bool := ownerContributed

/-- Source: DL 205/2003 [decreto] art. 43 n.º 1 (vigor 2019-01-22). Accessory sanctions are imposed by the ICNF board,
cumulatively with the coima, according to gravity and fault (inputs: the board decides, the infraction is
established). -/
def mayImposeAccessory (decidedByBoard infractionEstablished : Bool) : Bool :=
  decidedByBoard && infractionEstablished

/-! ## Art. 44 -/

inductive Entity
  | icnf
  | icnfBoard
  | asae
  | police
  | other
  deriving DecidableEq, Repr

/-- Source: DL 205/2003 [decreto] art. 44 n.º 1 (vigor 2019-01-22). Enforcement belongs to ICNF, ASAE and the police
(without prejudice to other entities competent by law). -/
def mayEnforce (e : Entity) : Bool :=
  match e with
  | .icnf | .asae | .police => true
  | _ => false

/-- Source: DL 205/2003 [decreto] art. 44 n.º 2 (vigor 2019-01-22). Only ICNF opens and investigates contra-ordenação
proceedings. -/
def mayInstruct (e : Entity) : Bool := e == .icnf

/-- Source: DL 205/2003 [decreto] art. 44 n.º 3 (vigor 2019-01-22). Only the ICNF board decides coimas and accessory
sanctions. -/
def mayDecide (e : Entity) : Bool := e == .icnfBoard

/-- Source: DL 205/2003 [decreto] art. 44 n.º 4 (vigor 2019-01-22). Autos are sent to ICNF within five days of being
drawn up. -/
def autoSentOnTime (drawnUp sent : Date) : Bool :=
  withinDaysAfter drawnUp sent 5

/-! ## Art. 45 and art. 52 -/

inductive Recipient
  | autuante
  | icnf
  | state
  | region
  deriving DecidableEq, Repr

inductive Territory
  | mainland
  | autonomousRegion
  deriving DecidableEq, Repr

/-- Source: DL 205/2003 [decreto] art. 45 a), c), d) (vigor 2019-01-22). Share of the proceeds of coimas in
milli-percent: 15 % to the entity that drew up the auto, 25 % to ICNF, 60 % to the State (alínea b) is revoked). -/
def mainlandShare : Recipient → Rate
  | .autuante => 15000
  | .icnf => 25000
  | .state => 60000
  | .region => 0

/-- Source: DL 205/2003 [decreto] art. 52 n.º 1 (vigor 2019-01-22). In the Regiões Autónomas the revenue of coimas
reverts to the regional administration (read as the whole proceeds, displacing art. 45). -/
def regionShare : Territory → Recipient → Rate
  | .mainland, r => mainlandShare r
  | .autonomousRegion, .region => 100000
  | .autonomousRegion, _ => 0

/-- Amount of a collected coima that goes to `r`, in units of 10⁻⁵ cent. -/
def coimaFor (t : Territory) (coima : Cents) (r : Recipient) : Int := scaled coima (regionShare t r)

/-- The shares always exhaust the coima: no gap, no overlap, in both territories. -/
theorem shares_sum_to_100_percent (t : Territory) :
    regionShare t .autuante + regionShare t .icnf + regionShare t .state + regionShare t .region = 100000 := by
  cases t <;> decide

/-- Art. 45 d) alone gives the State 60 %; with art. 52 n.º 1 the State gets nothing from coimas in a Region. -/
theorem art52_displaces_state_share :
    regionShare .mainland .state = 60000 ∧ regionShare .autonomousRegion .state = 0 := by
  decide

/-! ## Art. 49 -/

/-- Source: DL 205/2003 [decreto] art. 49 n.º 1 (vigor 2019-01-22). Stock accumulated up to 2002-12-31 and already declared
to the official body may be sold, ignoring the minimum requirements of annexes II-VII and IX, while it lasts. -/
def preexistingStockMayBeSold (accumulatedUntil : Date) (declared stockRemains : Bool) : Bool :=
  decide (accumulatedUntil.toDays ≤ (Date.mk 2002 12 31).toDays) && declared && stockRemains

/-- Source: DL 205/2003 [decreto] art. 49 n.º 2 (vigor 2019-01-22). Such stock is kept apart and labelled "MFR
preexistente" during storage, circulation and sale. -/
def preexistingStockHandledOk (keptSeparate labelled : Bool) : Bool := keptSeparate && labelled

/-! ## Art. 56 -/

/-- Source: DL 205/2003 [decreto] art. 56 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 30

end Law.Acts.DL_205_2003.P001
