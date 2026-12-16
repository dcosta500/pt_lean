import Law.Common

/-!
# Varios — batch 1931

## Articles formalized
* DL 77/2012 [corpo] art. 9-A (intermediate management grades of the CPL, I. P.; 3.º grau paid 40 % base and
  24,5 % representation expenses of the 1.º grau superior post).
* DL 130/2013 [corpo] art. 7 (notified bodies: request with a) to c); 10-day deadlines for changes and facts).
* DL 5/2014 [corpo] arts. 2 (six-year adoption of textbooks, shorter programme, cessation on revision),
  5 (teams of 3 to 5 specialists, at least one of a)/b), b) taught in 3 of the last 5 school years),
  6 (accreditation valid 3 to 6 years; list published ≥ 10 working days before the evaluation starts),
  12 (DGE decides in ≤ 15 working days; no changes after the final decision, only formal corrections communicated),
  18 (very serious economic contraordenações a) to c), and which paragraph of Lei 47/2006 art. 31 governs each).
* DL 95/2014 [corpo] arts. 4 (GPP impact report when three years of vigência are completed), 6 («porco preto»
  genetic requirements), 7 (60 consecutive days in class 2 open-air / class 3 extensive farms, piglets exempt),
  8 («porco preto de produção intensiva»: > 110 kg, class 1 or other class 2, ≥ 2 m² per animal), 13 (accessory
  sanctions; b) to d) at most two years from the final decision), 14 (auto de notícia sent to ASAE in 10 days),
  18 (transitional: stocks until exhausted; registered marks one year).
* DL 101/2015 [corpo] arts. 2 (incentives for doctors in underserved areas; computable ones: ≤ 5 working days
  leave, +2 holiday days + 1 per 5 years, 11 consecutive working days, ≤ 15 days/year of research, doubled unpaid
  leave cap), 3 (relocation allowance = 15 days of ajuda de custo, single payment next month, exclusions),
  4 (placement incentive 40 % of the first position of assistente, 12 months/year, for six years).
* DL 26/2016 [corpo] arts. 6 (mandatory mentions on pre-packed-for-direct-sale foods; < 10 cm² reduced set),
  9 (lot indication and exemptions), 12 (destination of the fines), 15 (180-day transition; 15 working days for
  meat origin).
* DL 70/2019 [corpo] arts. 11 (therapeutic plan completed within 60 days of admission), 12 (common / open regime
  and its conditions).

Triaged: DL 101/2015 art. 6 (superseded: the 30-day deadline applies only "em 2015").

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Law.scaled`), exact, no rounding (none set by the texts).
* Reference amounts outside the batch (remuneration of the 1.º grau superior post, daily ajuda de custo, first
  position of assistente, unpaid-leave cap of DL 177/2009 art. 25) are parameters.
* Working days are counts (holiday calendar outside the text); calendar years use a local `addYears` (Feb 29
  clamped). Days elapsed are `Nat` counts from the stated trigger. Entry-into-force dates of the acts (not in the
  batch) are parameters.
* Judgement facts (risk of absconding, adequacy of the regime, "reconhecida competência", Portaria 636/2009
  requirements, the ministerial despacho) are `Bool` inputs.
* DL 5/2014 art. 2: school years are counted as `Nat`; the adoption ends at the earliest of: 6 years, the end of
  a shorter programme (n.º 2), or a cessation despacho on revision (n.º 3).
* DL 95/2014 art. 6 n.º 1 b): «varrascos da raça Duroc em linha pura (100 %), ou cruzados de alentejano (50 % ou
  75 %)» is ambiguous: reading A lets the boar be a pure Duroc or a 50 %/75 % cross; reading B allows only a pure
  Duroc boar and reads the percentages as describing the piglets. Under B a 75 % piglet cannot arise from a pure
  sow (`readingB_no_75`), while A produces it (`readingA_yields_75`). Note, not a finding.
* DL 95/2014 art. 8: the 2 m² minimum is read as applying to both farm classes listed. The «porco preto» genetic
  requirements of art. 6 apply to every denomination associated with «porco preto», so also to the intensive one.
  Art. 7 (open-air/extensive housing) is read as not applying to the intensive denomination (lex specialis:
  art. 8 requires class 1 or the class 2 categories *not* in art. 7 n.º 1).
* DL 26/2016 art. 12: the DB shows two n.º 3. Art. 11 n.º 1 is revoked and every remaining contraordenação is
  económica, so the second n.º 3 (RJCE) always governs and the 60/30/10 split is unreachable
  (`split603010_unreachable`); art. 13 n.º 2 (regional revenue) prevails in the autonomous regions.
* DL 95/2014 art. 13 n.º 2: reopening needs the legal conditions, but the sanction itself cannot outlast the
  two-year maximum of n.º 3 («sem prejuízo do prazo máximo»); `reopeningAllowed` encodes that reading.
* DL 70/2019 art. 12 n.º 8: "um quarto da pena" is `4 · served ≥ sentence` (days).

## Findings
None.

## Notes (not findings)
* DL 101/2015: the placement incentive lasts six years (art. 4 n.º 5) while the relocation allowance requires a
  five-year stay (art. 3 n.º 4); a doctor leaving after 5–6 years keeps both (`allowance_kept_before_incentive_ends`).
* DL 101/2015 art. 2 n.º 3 e): the extra holiday grows without bound with years of service (`holidayBonus_monotone`).
* DL 77/2012 art. 9-A n.º 4 sets pay only for the 3.º grau; 1.º and 2.º grau pay is not set here.
* Left out: the notification procedure of DL 130/2013 art. 7 n.º 2 c)/d) (annual reports, no deadline in the text);
  DL 5/2014 art. 6 n.ºs 1–5 (procedure, organisational); DL 95/2014 art. 4 n.º 1 (competences); DL 101/2015
  art. 2 n.º 3 a), c), d), f), j), k) (non-computable preferences, modelled only as a list of incentives).
-/

namespace Law.Acts.Varios.P1931
open Law

/-- Same day `k` years later, Feb 29 clamped to Feb 28 in a common year. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## DL 77/2012 art. 9-A -/

inductive CplPost
  | diretorDepartamento | diretorExecutivoN1 | diretorExecutivoN2 | diretorUnidade
  | diretorTecnico | coordenadorNucleo
  deriving DecidableEq, Repr

/-- Source: DL 77/2012 [corpo] art. 9-A n.º 1 (vigor 2026-05-05). Intermediate management grade of each CPL post
(n.ºs 1 to 3). -/
def cplGrade : CplPost → Nat
  | .diretorDepartamento | .diretorExecutivoN1 => 1
  | .diretorExecutivoN2 | .diretorUnidade => 2
  | .diretorTecnico | .coordenadorNucleo => 3

/-- Source: DL 77/2012 [corpo] art. 9-A n.º 4 (vigor 2026-05-05). Pay of a 3.º grau post: (base, representation
expenses) = (40 %, 24,5 %) of the 1.º grau superior post's, in 10⁻⁵ cent; `none` for grades whose pay n.º 4 does not set. -/
def cplGrade3Pay (p : CplPost) (superiorBase superiorRepresentation : Cents) : Option (Int × Int) :=
  if cplGrade p = 3 then some (scaled superiorBase 40000, scaled superiorRepresentation 24500) else none

theorem cplGrade3Pay_below_superior (p : CplPost) (b r : Cents) (hb : 0 ≤ b) (hr : 0 ≤ r) (x y : Int)
    (h : cplGrade3Pay p b r = some (x, y)) : x ≤ b * 100000 ∧ y ≤ r * 100000 := by
  unfold cplGrade3Pay at h
  split at h
  · simp only [Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    unfold scaled; simp only [Cents] at *; constructor <;> omega
  · cases h

/-! ## DL 130/2013 art. 7 -/

structure NotificationRequest where
  accreditationCertificate : Bool  -- a) IPAC certificate and technical annex covering the scope
  activitiesDescription : Bool     -- b)
  commitmentDeclaration : Bool     -- c) participation in the group of notified bodies

/-- Source: DL 130/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). A body is authorised to act once its request to
the IPQ carries a), b) and c). -/
def notificationComplete (r : NotificationRequest) : Bool :=
  r.accreditationCertificate && r.activitiesDescription && r.commitmentDeclaration

/-- Source: DL 130/2013 [corpo] art. 7 n.º 2 (vigor 1900-01-01). a) copy of certificate changes and b) mandatory
information are sent within 10 days of the change / fact. -/
def notifiedBodyReportOnTime (daysSinceEvent : Nat) : Bool := daysSinceEvent ≤ 10

/-! ## DL 5/2014 -/

/-- Source: DL 5/2014 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Adoption of textbooks lasts, as a rule, six years.
Also n.º 2 (shorter programme: the adoption lasts while the programme does) and n.º 3 (cessation by despacho on
revision). Returns the school year in which the adoption ends. -/
def adoptionEnd (start : Nat) (shorterProgrammeEnd cessation : Option Nat) : Nat :=
  let base := match shorterProgrammeEnd with
    | some e => if e < start + 6 then e else start + 6
    | none => start + 6
  match cessation with
  | some c => if c < base then c else base
  | none => base

theorem adoption_at_most_six (s : Nat) (p c : Option Nat) : adoptionEnd s p c ≤ s + 6 := by
  unfold adoptionEnd
  cases p <;> cases c <;> simp only <;> (repeat' split) <;> omega

inductive SpecialistKind
  | higherEducation  -- a)
  | teacher          -- b)
  | society          -- c)
  | otherExpert      -- d)
  deriving DecidableEq, Repr

structure Specialist where
  kind : SpecialistKind
  yearsTaughtInLast5 : Nat  -- relevant for b)
  recognisedCompetence : Bool

/-- Source: DL 5/2014 [corpo] art. 5 n.º 1 b) (vigor 1900-01-01). A teacher counts under b) only if they taught
the subject at that level in at least three of the last five school years. -/
def specialistQualifies (s : Specialist) : Bool :=
  s.recognisedCompetence &&
    (s.kind != .teacher || decide (3 ≤ s.yearsTaughtInLast5 ∧ s.yearsTaughtInLast5 ≤ 5))

/-- Source: DL 5/2014 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Also n.º 1: 3 to 5 qualified specialists, at
least one of kind a) or b). -/
def teamValid (t : List Specialist) : Bool :=
  decide (3 ≤ t.length ∧ t.length ≤ 5) && t.all specialistQualifies &&
    t.any (fun s => s.kind == .higherEducation || s.kind == .teacher)

/-- Source: DL 5/2014 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Accreditation validity (fixed by the decision of
n.º 6) between three and six years. -/
def accreditationValidityOk (years : Nat) : Bool := 3 ≤ years && years ≤ 6

/-- Source: DL 5/2014 [corpo] art. 6 n.º 7 (vigor 1900-01-01). The list of accredited entities is published at
least 10 working days before the evaluation procedure starts. -/
def accreditedListOnTime (workingDaysBeforeStart : Nat) : Bool := 10 ≤ workingDaysBeforeStart

/-- Source: DL 5/2014 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The DGE head decides on certification within 15
working days of receiving the declarations (clarification requests aside). -/
def certificationDecisionOnTime (workingDaysSinceReceipt : Nat) : Bool := workingDaysSinceReceipt ≤ 15

/-- Source: DL 5/2014 [corpo] art. 12 n.º 4 (vigor 1900-01-01). After the final decision no change is admitted;
mere formal corrections are allowed only if communicated to the DGE. -/
def postDecisionChangeAllowed (afterFinalDecision formalCorrection communicated : Bool) : Bool :=
  !afterFinalDecision || (formalCorrection && communicated)

inductive TextbookOffence
  | noRequiredChanges   -- a)
  | tiedSale            -- b)
  | noCopyToDGE         -- c)
  deriving DecidableEq, Repr

/-- Source: DL 5/2014 [corpo] art. 18 n.º 2 (vigor 2021-07-28). Also n.ºs 1 and 3: every offence is a very
serious economic contraordenação (RJCE); a) and c) are processed under Lei 47/2006 art. 31 n.º 1 and n.º 3 a),
b) under art. 31 n.º 2 and n.º 3 b). Returns (instruction paragraph, alínea of n.º 3). -/
def textbookOffenceProcedure : TextbookOffence → Nat × Char
  | .noRequiredChanges | .noCopyToDGE => (1, 'a')
  | .tiedSale => (2, 'b')

/-! ## DL 95/2014 -/

/-- Source: DL 95/2014 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The GPP impact report is due when three years of
vigência are completed. -/
def impactReportDue (entryIntoForce : Date) : Date := addYears entryIntoForce 3

inductive SireType
  | durocPure
  | alentejanoCross (pct : Nat)  -- percentage of alentejano blood
  | other
  deriving DecidableEq, Repr

/-- Alentejano share (%) of the sire. -/
def sireShare : SireType → Nat
  | .durocPure => 0
  | .alentejanoCross p => p
  | .other => 0

/-- Alentejano share of a piglet from a pure alentejana sow. -/
def pigletShare (s : SireType) : Nat := (100 + sireShare s) / 2

structure Pig where
  pureAlentejana : Bool          -- registered in LGPS, livro de nascimentos, parents in livro de adultos
  crossFromPureSow : Bool        -- sow pure and registered in the alentejana herd book
  sire : SireType
  inCrossBook : Bool             -- inscribed in the livro de cruzados, certified by the LGPS managers
  cerdoIberico : Bool            -- n.º 2: origin «Cerdo Ibérico», requirements met with adaptations

/-- Source: DL 95/2014 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Reading A: the boar is a pure Duroc or a
50 %/75 % alentejano cross. -/
def sireOkA : SireType → Bool
  | .durocPure => true
  | .alentejanoCross p => p == 50 || p == 75
  | .other => false

/-- Source: DL 95/2014 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Reading B: only a pure Duroc boar. -/
def sireOkB : SireType → Bool
  | .durocPure => true
  | _ => false

/-- Source: DL 95/2014 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Also n.º 2 (Cerdo Ibérico). «Porco preto» may be
used for pure alentejana pigs (a) or certified crosses (b), under a given reading of the sire clause. -/
def porcoPretoGenetics (sireOk : SireType → Bool) (p : Pig) : Bool :=
  p.pureAlentejana || (p.crossFromPureSow && sireOk p.sire && p.inCrossBook) || p.cerdoIberico

theorem readingB_no_75 (s : SireType) (h : sireOkB s = true) : pigletShare s = 50 := by
  cases s <;> simp_all [sireOkB, pigletShare, sireShare]

theorem readingA_yields_75 : sireOkA (.alentejanoCross 50) = true ∧ pigletShare (.alentejanoCross 50) = 75 := by
  decide

inductive FarmClass
  | class1 | class2OpenAir | class2Other | class3Extensive | class3Other
  deriving DecidableEq, Repr

/-- Source: DL 95/2014 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Also n.º 2: at least 60 consecutive days before
slaughter in a class 2 (extensive or open-air intensive) or class 3 extensive farm, plus the Portaria 636/2009
arts. 14–18 requirements; piglets for slaughter may stay less. -/
def porcoPretoHousingOk (lastFarm : FarmClass) (consecutiveDays : Nat) (piglet portariaOk : Bool) : Bool :=
  (lastFarm == .class2OpenAir || lastFarm == .class3Extensive) && (piglet || 60 ≤ consecutiveDays) && portariaOk

/-- Source: DL 95/2014 [corpo] art. 8 (vigor 1900-01-01). «Porco preto de produção intensiva»: live weight over
110 kg, class 1 or a class 2 category not in art. 7 n.º 1, ≥ 2 m² (in dm², ≥ 200) per animal while fattening;
the art. 6 genetics also apply. -/
def intensiveLabelOk (geneticsOk : Bool) (liveWeightKg : Nat) (farm : FarmClass) (areaDm2PerAnimal : Nat) : Bool :=
  geneticsOk && 110 < liveWeightKg && (farm == .class1 || farm == .class2Other) && 200 ≤ areaDm2PerAnimal

/-- The housing classes of arts. 7 and 8 are disjoint. -/
theorem housing_classes_disjoint (f : FarmClass) (d : Nat) (p q g : Bool) (w a : Nat) :
    ¬ (porcoPretoHousingOk f d p q = true ∧ intensiveLabelOk g w f a = true) := by
  cases f <;> simp [porcoPretoHousingOk, intensiveLabelOk]

inductive AccessorySanction
  | forfeiture | professionBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 95/2014 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Sanctions b) to d) last at most two years (24
months) from the final conviction; forfeiture has no duration. -/
def accessoryDurationOk (s : AccessorySanction) (months : Nat) : Bool :=
  match s with
  | .forfeiture => true
  | _ => months ≤ 24

/-- Source: DL 95/2014 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Reopening / reissue only once the legal
conditions are met, and in any case no later than the end of the maximum duration. -/
def reopeningAllowed (monthsElapsed : Nat) (conditionsMet : Bool) : Bool :=
  conditionsMet || 24 ≤ monthsElapsed

/-- Source: DL 95/2014 [corpo] art. 14 n.º 3 (vigor 1900-01-01). An auto de notícia drawn up by an entity other
than ASAE is sent to it within 10 days. -/
def autoRemittedOnTime (byAsae : Bool) (daysSinceAuto : Nat) : Bool := byAsae || daysSinceAuto ≤ 10

/-- Source: DL 95/2014 [corpo] art. 18 (vigor 1900-01-01). n.º 1: products from slaughter before entry into force
may be sold until stocks run out; n.º 2: products bearing marks registered at entry into force may be sold for one
year. Otherwise the new rules apply. -/
def transitionalSaleAllowed (entry sale slaughter : Date) (registeredMarkAtEntry : Bool) : Bool :=
  decide (slaughter < entry) || (registeredMarkAtEntry && decide (sale < addYears entry 1))

/-! ## DL 101/2015 -/

/-- Source: DL 101/2015 [corpo] art. 2 n.º 3 e) (vigor 2017-01-28). Extra holiday days while in the underserved
post: 2 plus one per five years of effective service. -/
def holidayBonus (yearsOfService : Nat) : Nat := 2 + yearsOfService / 5

theorem holidayBonus_monotone (a b : Nat) (h : a ≤ b) : holidayBonus a ≤ holidayBonus b := by
  unfold holidayBonus; have := Nat.div_le_div_right (c := 5) h; omega

/-- Source: DL 101/2015 [corpo] art. 2 n.º 3 b) (vigor 2017-01-28). Also g) and i): leave up to 5 working days
around the start of functions; 11 consecutive working days of holiday in school holidays; at most 15 days a year of
research elsewhere. -/
def nonPecuniaryLimitsOk (startLeaveWorkingDays researchDaysThisYear : Nat) : Bool :=
  startLeaveWorkingDays ≤ 5 && researchDaysThisYear ≤ 15

/-- Source: DL 101/2015 [corpo] art. 2 n.º 3 g) (vigor 2017-01-28). Consecutive working days of holiday that may be
taken during the children's school holidays. -/
def schoolHolidayBlock : Nat := 11

/-- Source: DL 101/2015 [corpo] art. 2 n.º 3 h) (vigor 2017-01-28). The cap on unpaid-leave duration of DL 177/2009
art. 25 (parameter) is doubled. -/
def unpaidLeaveCap (generalCap : Nat) : Nat := 2 * generalCap

/-- Source: DL 101/2015 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Relocation allowance = 15 days of ajuda de custo;
n.º 4: not due to doctors not bound to an SNS service at recruitment, nor to those who left before five years. -/
def relocationAllowance (dailyAllowance : Cents) (boundToSnsAtRecruitment : Bool) (yearsStayed : Nat)
    (stillInPost : Bool) : Cents :=
  if boundToSnsAtRecruitment && (stillInPost || 5 ≤ yearsStayed) then 15 * dailyAllowance else 0

/-- Source: DL 101/2015 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Also n.º 3: single payment in the month after the
start of functions (month index, months counted consecutively). -/
def relocationPaymentMonth (startMonth : Nat) : Nat := startMonth + 1

/-- Source: DL 101/2015 [corpo] art. 4 n.º 2 (vigor 2021-01-01). Also n.ºs 1 and 5: monthly incentive, 12 months a
year, 40 % of the first position of assistente, while in the post and for at most six years (72 months). -/
def placementIncentive (firstPositionPay : Cents) (monthsSincePlacement : Nat) (inPost : Bool) : Int :=
  if inPost && monthsSincePlacement < 72 then scaled firstPositionPay 40000 else 0

theorem allowance_kept_before_incentive_ends (d p : Cents) (m : Nat) (h5 : 60 ≤ m) (h6 : m < 72) :
    relocationAllowance d true (m / 12) false = 15 * d ∧ placementIncentive p m true = scaled p 40000 := by
  have : 5 ≤ m / 12 := by omega
  simp [relocationAllowance, placementIncentive, this, h6]

/-- Total placement incentive over a full six-year stay: 72 monthly payments. -/
theorem incentive_total_72 (p : Cents) :
    ((List.range 100).map (fun m => placementIncentive p m true)).foldl (· + ·) 0 = 72 * scaled p 40000 := by
  simp only [placementIncentive, Bool.true_and]
  generalize scaled p 40000 = x
  simp [List.range_succ]
  omega

/-! ## DL 26/2016 -/

inductive Mention
  | name | allergens | netQuantity | packingDate | storage | instructions | origin | operator
  deriving DecidableEq, Repr

/-- Source: DL 26/2016 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Also n.º 4: mandatory mentions on the label of a
food pre-packed for direct sale; e) and f) only when applicable; c) except the cases of annex IX n.º 1; below
10 cm² of largest face only a) to d) must be on the label (the rest may be supplied otherwise). -/
def labelRequires (m : Mention) (storageApplicable instructionsApplicable netQtyExempt : Bool)
    (largestFaceMm2 : Nat) : Bool :=
  let small := largestFaceMm2 < 1000
  match m with
  | .name | .allergens | .packingDate => true
  | .netQuantity => !netQtyExempt
  | .storage => storageApplicable && !small
  | .instructions => instructionsApplicable && !small
  | .origin | .operator => !small

inductive LotExemption
  | farmProduceToPacking   -- a)
  | retailUnpackedOrDirect -- b)
  | smallOrFancy           -- c)
  | iceCreamSingleDose     -- d)
  | collectiveCatering     -- e)
  deriving DecidableEq, Repr

/-- Source: DL 26/2016 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Also n.ºs 3 and 7: a food may be marketed only
with a lot indication, unless exempt under n.º 3 or the durability date shows at least day and month in order. -/
def lotIndicationRequired (exemption : Option LotExemption) (dateWithDayMonth : Bool) : Bool :=
  exemption.isNone && !dateWithDayMonth

/-- Source: DL 26/2016 [corpo] art. 9 n.º 4 (vigor 1900-01-01). The lot indication is preceded by «L» unless it is
clearly distinct from the other labelling. -/
def lotPrefixOk (startsWithL clearlyDistinct : Bool) : Bool := startsWithL || clearlyDistinct

inductive FineDestination
  | rjce              -- second n.º 3: distribution under the RJCE
  | split603010       -- first n.º 3: 60 % State, 30 % ASAE, 10 % DGAV
  | autonomousRegion  -- art. 13 n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 26/2016 [corpo] art. 12 n.º 3 (vigor 2021-07-28). Destination of fines: in the autonomous regions,
regional revenue (art. 13, which n.º 3 reserves); economic contraordenações under the RJCE; otherwise 60/30/10. -/
def fineDestination (inRegion economic : Bool) : FineDestination :=
  if inRegion then .autonomousRegion else if economic then .rjce else .split603010

/-- Source: DL 26/2016 [corpo] art. 11 n.º 2 (vigor 2021-07-28). Every surviving contraordenação of the decree
(n.º 1 revoked) is económica. -/
def offenceIsEconomic (_alinea : Char) : Bool := true

theorem split603010_unreachable (r : Bool) (a : Char) :
    fineDestination r (offenceIsEconomic a) ≠ .split603010 := by
  cases r <;> simp [fineDestination, offenceIsEconomic]

/-- Source: DL 26/2016 [corpo] art. 15 (vigor 1900-01-01). Non-conforming non-pre-packed products complying with
DL 560/99 may be sold for 180 days from entry into force; for the meat-origin indication the transition is 15
working days. -/
def oldLabelSaleAllowed (daysSinceEntry workingDaysSinceEntry : Nat) (meatOriginIssue : Bool) : Bool :=
  if meatOriginIssue then workingDaysSinceEntry < 15 else daysSinceEntry < 180

/-! ## DL 70/2019 -/

/-- Source: DL 70/2019 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The therapeutic and rehabilitation plan is
completed within 60 days of admission to the unit. -/
def therapeuticPlanOnTime (daysSinceAdmission : Nat) : Bool := daysSinceAdmission ≤ 60

inductive Regime
  | common | openInside | openOutside
  deriving DecidableEq, Repr

structure Inmate where
  consents : Bool
  noAbscondingRisk : Bool           -- n.º 5 a)
  adequate : Bool                   -- n.º 5 b)
  imputable : Bool                  -- imputável internado
  code14Requirements : Bool         -- Code art. 14 n.ºs 2–3 (only relevant for imputáveis, n.º 6)
  successfulJudicialLeave : Bool    -- n.ºs 7–8
  servedDays : Nat
  sentenceDays : Nat
  pendingPreventiveDetention : Bool -- n.º 8
  preventiveInternment : Bool       -- n.º 9, CPP art. 202 n.º 2

/-- Source: DL 70/2019 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Also n.ºs 3, 6 to 9: conditions for each
regime; the common regime applies whenever the open one is not available. -/
def regimeAllowed (i : Inmate) : Regime → Bool
  | .common => true
  | .openInside => i.consents && i.noAbscondingRisk && i.adequate && (!i.imputable || i.code14Requirements)
  | .openOutside =>
      i.consents && i.noAbscondingRisk && i.adequate && i.successfulJudicialLeave && !i.preventiveInternment &&
        (!i.imputable || (decide (i.sentenceDays ≤ 4 * i.servedDays) && !i.pendingPreventiveDetention))

/-- An imputable inmate who has served less than a quarter of the sentence is never placed in the open regime
outside. -/
theorem imputable_quarter_needed (i : Inmate) (h : i.imputable = true) (hq : 4 * i.servedDays < i.sentenceDays) :
    regimeAllowed i .openOutside = false := by
  simp [regimeAllowed, h]
  intro _ _ _ _ _ h'
  omega

/-- Open regime requires consent. -/
theorem open_requires_consent (i : Inmate) (h : i.consents = false) (r : Regime) (hr : r ≠ .common) :
    regimeAllowed i r = false := by
  cases r <;> simp_all [regimeAllowed]

end Law.Acts.Varios.P1931
