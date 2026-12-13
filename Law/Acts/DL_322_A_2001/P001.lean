import Law.Common

/-!
# DL 322-A/2001 (Regulamento Emolumentar dos Registos e Notariado, anexo) — batch 001

Articles formalized: 4 (validity of emolumentary exemptions), 18 (registo civil e nacionalidade), 20 (notariado),
21 (registo predial), 22 (registo comercial), 23 (RNPC), 24 (registo de navios), 25 (registo de automóveis).
Batch 002 (`P002.lean`) has arts. 27, 27-A, 27-C and 28; nothing is imported from it.

Units: money is `Cents` (statute "euros" times 100: `e 175` is 175 euros, `0,10` euros is `10`). Each article is in its
own sub-namespace (`Art18`, `Art20`, ...). A "verba" is encoded as a constructor of an inductive type plus a fee function.

Common modelling choices and readings:
* "até ao limite de X" after "acrescido de Y por cada prédio/navio a mais" (art. 21 n.os 1.2, 4.3, 5.3, 22.3, 23.2;
  art. 24 n.os 2.6 and 7.5.2; art. 18 n.os 6.2.2 b), 6.10.5, 7.1.1.1.1; art. 22 n.º 13.5.1; art. 24 n.º 7.5.2) is read
  as a cap on the *surcharge*, not on the whole fee. For art. 18 n.º 7.1.1.1.1 and art. 22 n.º 13.5.1 the alternative
  reading (cap on the whole fee) is also defined and compared (`docFee_readings_differ`).
* Percentages of an amount (50 %, 80 %, 10 %) are computed on cents; all statute amounts are whole euros or whole
  tens of cents, so no rounding arises except for "reduzido a metade"/"reduções": art. 25 n.º 14 says that amounts
  paid as a result of the *reductions* in "esta tabela" are rounded to the nearest euro, halves rounded up. That rule
  sits in art. 25 but speaks of "esta tabela", so it is applied (`halfReduced`) to every phrase "reduzido a metade" in
  arts. 20-25. Phrases of the form "é devido metade/50 %" (art. 18 n.º 6.13, art. 25 n.º 1.7) are read as plain
  fractions, not reductions, and are exact.
* Facts left to judgment are Boolean inputs (e.g. "tratando-se de bem a que se refere o n.º 1.6 do art. 25").
* Where the first item of a series is free ("por cada bem, além do primeiro") the caller says which kind the free
  first item is (`Holdings.first`); the statute does not say.

Findings: none claimed. Observed readings that differ are proved as theorems but are interpretation choices, not
errors of the law: `accessFee_bracket_not_monotone` (art. 25 n.º 5.3.2 read as "each access at the price of the whole
bracket" would make 1001 accesses cheaper than 1000; the marginal reading is monotone: `accessFee_monotone`),
`docFee_readings_differ`, `light_nameChange_readings_differ` (art. 25 n.º 1.5 vs 1.6).

Left out: art. 18 n.º 3.5 (which conservatória receives the fee), n.º 11 and the equivalent "emolumentos pessoais são
pagos pelo IRN" rules (art. 21 n.º 14, art. 22 n.º 22, art. 25 n.os 8-9: bookkeeping), art. 21 n.os 1-1.1 (what the
fee includes), art. 22 n.º 1 and art. 25 n.º 1.13 (inclusion), art. 23 n.º 8.1.1.1 beyond the 100 included accesses
(the text gives no price for further accesses), art. 23 n.º 8.2.3.1 above 1000 records (no price given), art. 25
n.º 4.1 (the DB text of the amount ends in "5..." and is unreadable), art. 25 n.º 8 and art. 22 n.º 1 ("valor único")
are not computations. Revoked verbas are not modelled.
-/

namespace Law.Acts.DL_322_A_2001.P001

open Law

/-- `n` euros in cents. -/
def e (n : Int) : Cents := n * 100

/-- Minimum of two amounts (written with `if` so that `omega` can reason about it). -/
def cmin (a b : Int) : Int := if a ≤ b then a else b

/-- Maximum of two amounts. -/
def cmax (a b : Int) : Int := if a ≤ b then b else a

/-- Round cents to the nearest euro, an exact half going up (art. 25 n.º 14). For non-negative amounts. -/
def roundEuro (x : Cents) : Cents := (x + 50) / 100 * 100

/-- Half of an emolument as a "redução" subject to the rounding of art. 25 n.º 14. -/
def halfReduced (x : Cents) : Cents := roundEuro (x / 2)

/-- `x` plus the same amount again when urgent ("é devido o valor do emolumento correspondente ao ato"). -/
def urgentFee (urgent : Bool) (x : Cents) : Cents := if urgent then 2 * x else x

/-- Ceiling division on naturals. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-! ## Art. 4 — validity of emolumentary exemptions -/

namespace Art4

/-- Source: DL 322-A/2001 [anexo] art. 4 (vigor 2003-09-22). Years of validity of a norm granting emolumentary
exemptions or reductions: four years, or a shorter period if the norm provides one; `none` (no time limit) if the norm
is given a structural character. A longer period provided by the norm is not covered by the text and is capped at 4. -/
def validityYears (shorterPeriodYears : Option Nat) (structural : Bool) : Option Nat :=
  if structural then none
  else some (match shorterPeriodYears with
    | some k => if k ≤ 4 then k else 4
    | none => 4)

/-- Source: DL 322-A/2001 [anexo] art. 4 (vigor 2003-09-22). Whether the exemption norm that began on `start` is
still in force on `on` (it stops at the fourth anniversary at the latest). -/
def inForce (start on : Date) (shorterPeriodYears : Option Nat) (structural : Bool) : Bool :=
  decide (start ≤ on) &&
    match validityYears shorterPeriodYears structural with
    | none => true
    | some n => decide (on < ⟨start.y + n, start.m, start.d⟩)

theorem validity_le_four (s : Option Nat) (b : Bool) (n : Nat)
    (h : validityYears s b = some n) : n ≤ 4 := by
  unfold validityYears at h
  cases b <;> cases s <;> simp at h <;> split at h <;> simp at h <;> omega

theorem structural_never_expires (start on : Date) (s : Option Nat) (h : start ≤ on) :
    inForce start on s true = true := by
  simp [inForce, validityYears, h]

theorem expired_after_four_years : inForce ⟨2020, 1, 1⟩ ⟨2024, 1, 1⟩ none false = false := by decide

end Art4

/-! ## Art. 18 — registo civil e nacionalidade -/

namespace Art18

/-- Acts and procedures priced in art. 18 (single-amount verbas). -/
inductive CivilAct where
  | transcription | nationalityAttribution | acquisitionAdult | acquisitionIncapaz | nationalityLoss
  | marriageOutsideHours | marriage | marriageCertificateSupply | impedimentDispensation | minorAuthorizationSupply
  | prenupTypical | prenupAtypical | prenupRegistrationOtherEntity | judicialJustification | simpleRectification
  | divorceByConsent | divorceWithPartition | partitionAndRegistry | documentRectification | separationConversion
  | nameChange | surnameDeprivation | surnameAuthorization | maintenanceOfAdultChildren | familyHome
  | agreementChange | heirsHabilitation | heirsHabilitationAndRegistry | heirsHabilitationAndPartition
  | heirsPartitionAndRegistry | certificateSupply | recordCertificate | abonoCertificate | negativeCertificate
  | nationalityCertificate | incompleteProcessCertificate | nameConsultation | onomasticOpinion
  | foreignDeedTranscription | deedInformation
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 1, 2.1.1, 2.2.1, 2.2.2, 2.3.1, 2.3.2, 3.1, 3.2, 3.4.1-3.4.3, 4, 4.1, 4.2, 5,
5.1, 6.1-6.4, 6.5-6.9, 6.10.1-6.10.4, 6.11, 7.1.1, 7.1.2, 7.1.3, 7.2, 7.4, 9, 9.1, 10.1, 10.2 (vigor 2020-04-01). Fee of
each act of the civil-registry table. -/
def fee : CivilAct → Cents
  | .transcription => e 180
  | .nationalityAttribution => e 175
  | .acquisitionAdult => e 250
  | .acquisitionIncapaz => e 200
  | .nationalityLoss => e 150
  | .marriageOutsideHours => e 200
  | .marriage => e 120
  | .marriageCertificateSupply => e 100
  | .impedimentDispensation => e 60
  | .minorAuthorizationSupply => e 60
  | .prenupTypical => e 100
  | .prenupAtypical => e 160
  | .prenupRegistrationOtherEntity => e 30
  | .judicialJustification => e 100
  | .simpleRectification => e 40
  | .divorceByConsent => e 280
  | .divorceWithPartition => e 625
  | .partitionAndRegistry => e 375
  | .documentRectification => e 100
  | .separationConversion => e 100
  | .nameChange => e 200
  | .surnameDeprivation => e 75
  | .surnameAuthorization => e 75
  | .maintenanceOfAdultChildren => e 120
  | .familyHome => e 120
  | .agreementChange => e 100
  | .heirsHabilitation => e 150
  | .heirsHabilitationAndRegistry => e 375
  | .heirsHabilitationAndPartition => e 425
  | .heirsPartitionAndRegistry => e 375
  | .certificateSupply => e 100
  | .recordCertificate => e 20
  | .abonoCertificate => e 10
  | .negativeCertificate => e 25
  | .nationalityCertificate => e 35
  | .incompleteProcessCertificate => e 50
  | .nameConsultation => e 50
  | .onomasticOpinion => e 75
  | .foreignDeedTranscription => e 45
  | .deedInformation => e 25

/-- Nationality procedures of n.os 2.1 to 2.3.1 (those covered by n.º 2.4). -/
def isNationalityProcedure : CivilAct → Bool
  | .nationalityAttribution | .acquisitionAdult | .acquisitionIncapaz | .nationalityLoss => true
  | _ => false

/-- How a procedure ended. -/
inductive Outcome where
  | concluded | abandonedByParties | liminarRejection
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 2.4 e 6.13 (vigor 2020-04-01). Fee due for an act given how it ended:
liminar rejection of a nationality procedure: the whole fee (n.º 2.4); desistência or non-conclusion for reasons
attributable to the parties: half (n.º 6.13); otherwise the whole fee. `none` where the article says nothing (liminar
rejection of a non-nationality act). -/
def feeDue (a : CivilAct) : Outcome → Option Cents
  | .concluded => some (fee a)
  | .abandonedByParties => some (fee a / 2)
  | .liminarRejection => if isNationalityProcedure a then some (fee a) else none

/-- Kinds of goods in the partition surcharges (n.º 1.6 of art. 25 = light vehicles). -/
inductive GoodKind where
  | immovableOrShare | movable | lightVehicle
  deriving DecidableEq, Repr

/-- Surcharge per good beyond the first: 30 euros per immovable, quota or share, 20 per movable, 15 per good of art. 25
n.º 1.6. -/
def goodSurcharge : GoodKind → Cents
  | .immovableOrShare => e 30
  | .movable => e 20
  | .lightVehicle => e 15

/-- Goods adjudicated to one partitioner, and the kind of the free first good. -/
structure Holdings where
  immovables : Nat
  movables : Nat
  lightVehicles : Nat
  first : GoodKind

/-- Surcharge for the goods of one partitioner beyond the first. -/
def Holdings.extra (h : Holdings) : Cents :=
  let imm := if h.first = .immovableOrShare then h.immovables - 1 else h.immovables
  let mov := if h.first = .movable then h.movables - 1 else h.movables
  let lig := if h.first = .lightVehicle then h.lightVehicles - 1 else h.lightVehicles
  goodSurcharge .immovableOrShare * imm + goodSurcharge .movable * mov + goodSurcharge .lightVehicle * lig

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.2.2 b) e 6.10.5 (vigor 2020-04-01). Total surcharge for goods beyond the
first of each partitioner, capped at 30 000 euros. -/
def goodsSurcharge (hs : List Holdings) : Cents :=
  cmin (e 30000) (hs.foldl (fun acc h => acc + h.extra) 0)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.2, 6.2.1 e 6.2.2 (vigor 2020-04-01). Fee of a divorce/separation process
with partition (625 euros) or of the partition and registry alone (375 euros), including registrations of movables and of
the acquisition of immovables by one partitioner, plus 125 euros if the other partitioner also registers immovables, plus
the goods surcharge. -/
def divorcePartitionFee (partitionOnly otherAcquiresImmovables : Bool) (hs : List Holdings) : Cents :=
  (if partitionOnly then fee .partitionAndRegistry else fee .divorceWithPartition)
    + (if otherAcquiresImmovables then e 125 else 0) + goodsSurcharge hs

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.10.1 a 6.10.5.2 (vigor 2020-04-01). Fee of the simplified succession
procedure: base fee of the chosen act; for n.º 6.10.2 plus the goods surcharge (n.º 6.10.5, goods beyond the first);
for n.os 6.10.3 and 6.10.4 plus 125 euros per registration of acquisition of immovables and the goods surcharge
(n.º 6.10.5.1); plus 50 euros when the procedure concerns the heirs or the partition of husband and wife (n.º 6.10.5.2). -/
def successionFee (a : CivilAct) (spouses : Bool) (acquisitionRegistrations : Nat) (hs : List Holdings) : Cents :=
  fee a + (if spouses then e 50 else 0) +
    match a with
    | .heirsHabilitationAndRegistry => goodsSurcharge (hs.take 1)
    | .heirsHabilitationAndPartition | .heirsPartitionAndRegistry =>
        e 125 * (acquisitionRegistrations : Int) + goodsSurcharge hs
    | _ => 0

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 6.14 (vigor 2020-04-01). Database consultations in processes 6.1, 6.2,
6.2.1 and 6.10: each costs the lowest price of an online (or paper, if no online one exists) certidão of each kind of
registry (`lowestCertificateFee`, an input). Due even if the property is not described (n.º 6.14.1), but only if there
is no valid permanent-certificate access code and no paper certificate is presented (n.º 6.14.2). -/
def consultationFee (lowestCertificateFee : Cents) (consultations : Nat) (validAccessCode paperCertificatePresented : Bool) :
    Cents :=
  if validAccessCode || paperCertificatePresented then 0 else lowestCertificateFee * (consultations : Int)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 7.1.1.1 e 7.1.1.1.1 (vigor 2020-04-01). Certidão of a document or
process: 30 euros up to 10 pages, plus 1 euro per page beyond the tenth, the surcharge capped at 150 euros. -/
def documentCertificateFee (pages : Nat) : Cents :=
  e 30 + cmin (e 150) (e 1 * ((pages - 10 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 7.1.1.1 e 7.1.1.1.1 (vigor 2020-04-01). Alternative reading in which 150
euros caps the whole fee. -/
def documentCertificateFeeTotalCap (pages : Nat) : Cents :=
  cmin (e 150) (e 30 + e 1 * ((pages - 10 : Nat) : Int))

theorem docFee_readings_differ : documentCertificateFee 200 ≠ documentCertificateFeeTotalCap 200 := by decide

theorem docFee_le_180 (p : Nat) : documentCertificateFee p ≤ e 180 := by
  unfold documentCertificateFee cmin e; split <;> omega

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 7.3 (vigor 2020-04-01). Uncertified photocopy: 1 euro per page or fraction
(pages counted with fractions already rounded up by the caller). -/
def photocopyFee (pages : Nat) : Cents := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 13.1.1 (vigor 2020-04-01). Monthly electronic access: 250 euros per month,
the subscription being compulsorily for at least one year; the commitment for a subscription of `months` months. -/
def monthlyAccessCommitment (months : Nat) : Cents := e 250 * ((if months < 12 then 12 else months : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.1.2 e 13.1.3 (vigor 2020-04-01). Electronic access for scientific or
genealogical research: 20 euros per period of three hours; paper information for the same purpose: 10 euros per hour.
Started periods/hours are counted as whole (a reading: the text says "por cada"). `minutes` of consultation. -/
def researchAccessFee (electronic : Bool) (minutes : Nat) : Cents :=
  if electronic then e 20 * (ceilDiv minutes 180 : Nat) else e 10 * (ceilDiv minutes 60 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.2.1 e 13.2.2 (vigor 2020-04-01). Statistical access without identifying
persons: 100 euros national information, 30 euros at municipal level. -/
def statisticalAccessFee (national : Bool) : Cents := if national then e 100 else e 30

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.3.1 e 13.3.2.1-13.3.2.3 (vigor 2020-04-01). Information service: for
scientific or statistical research needing special computing, the effective cost plus 10 %; for other lawful purposes
0,10 euros per person, 100 euros per half-yearly list or 200 euros per yearly list. -/
inductive InfoService where
  | researchSpecial (effectiveCost : Cents)
  | otherPerPerson (persons : Nat)
  | halfYearlyList | yearlyList

def infoServiceFee : InfoService → Cents
  | .researchSpecial c => c + c / 10
  | .otherPerPerson n => 10 * (n : Int)
  | .halfYearlyList => e 100
  | .yearlyList => e 200

theorem abandoned_is_half (a : CivilAct) : feeDue a .abandonedByParties = some (fee a / 2) := rfl

theorem liminar_full_for_nationality :
    feeDue .acquisitionAdult .liminarRejection = some (e 250) := by decide

/-- Rejection vs abandonment: for a nationality act, abandonment pays half while liminar rejection pays all. -/
theorem nationality_liminar_dearer_than_abandonment :
    feeDue .nationalityLoss .abandonedByParties = some (e 75) ∧ feeDue .nationalityLoss .liminarRejection = some (e 150) := by
  decide

theorem goodsSurcharge_le (hs : List Holdings) : goodsSurcharge hs ≤ e 30000 := by
  unfold goodsSurcharge cmin e; split <;> omega

theorem consultation_zero_with_code (l : Cents) (n : Nat) (b : Bool) : consultationFee l n true b = 0 := by
  simp [consultationFee]

end Art18

/-! ## Art. 20 — notariado -/

namespace Art20

/-- Kinds of act in a deed (n.º 1.1). -/
inductive DeedKind where
  | saleExchange | gift | horizontalProperty | surfaceRight | financialLeasing | mortgageOrGuarantee
  | loanOrCredit | mortgageReinforcement | debtReceipt | habilitation | partition | conferenceOfGifts | division
  | willRevocation | justification | companyConstitution | capitalIncrease | lossCapitalReduction
  | otherCompanyChange | mergerSplitTransformation | dissolution | restatingPact | other
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.1 (vigor 2007-01-18). Fee per act titled in a deed (n.os 1.1.1 to 1.1.23);
the third argument is not used here (extra habilitations are `extraHabilitations`). -/
def actFee : DeedKind → Cents
  | .saleExchange => e 175 | .gift => e 175 | .horizontalProperty => e 208 | .surfaceRight => e 208
  | .financialLeasing => e 130 | .mortgageOrGuarantee => e 122 | .loanOrCredit => e 142
  | .mortgageReinforcement => e 100 | .debtReceipt => e 100 | .habilitation => e 146 | .partition => e 232
  | .conferenceOfGifts => e 155 | .division => e 155 | .willRevocation => e 90 | .justification => e 155
  | .companyConstitution => e 77 | .capitalIncrease => e 84 | .lossCapitalReduction => e 85
  | .otherCompanyChange => e 167 | .mergerSplitTransformation => e 167 | .dissolution => e 77
  | .restatingPact => e 150 | .other => e 110

/-- One act titled in a deed: its kind, the number of described goods (relevant for gifts and partitions) and, for a
habilitation, the number of habilitations beyond the first. -/
structure DeedAct where
  kind : DeedKind
  goods : Nat := 0
  extraHabilitations : Nat := 0

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.2 (vigor 2007-01-18). For gifts (n.º 1.1.2) and partitions (n.º 1.1.11),
50 euros per described good, at most 800 euros. -/
def goodsSurcharge (k : DeedKind) (goods : Nat) : Cents :=
  match k with
  | .gift | .partition => cmin (e 800) (e 50 * (goods : Int))
  | _ => 0

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 1.1 e 1.1.10.1 (vigor 2007-01-18). Fee of one act in a deed, with the
73 euros for each habilitation beyond the first and the goods surcharge of n.º 1.2. -/
def deedActFee (a : DeedAct) : Cents :=
  actFee a.kind + (if a.kind = .habilitation then e 73 * (a.extraHabilitations : Int) else 0)
    + goodsSurcharge a.kind a.goods

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.1 (vigor 2007-01-18). A deed's fee is charged "por cada acto titulado":
the sum of the fees of its acts. -/
def deedFee (acts : List DeedAct) : Cents := (acts.map deedActFee).foldl (· + ·) 0

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.3 (vigor 2007-01-18). Distrate, resolution or revocation of a notarial act:
80 % of the emolument of that act, when no other amount is expressly provided (the revocation of a will has its own
n.º 1.1.14 and the caller must not use this for it). -/
def revocationFee (actEmolument : Cents) : Cents := actEmolument * 80 / 100

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 1.4 a 1.6 (vigor 2007-01-18). Public or international will, approval or opening
of a closed will: 150 euros; other loose instruments except protests: 37 euros; registration at the Conservatória dos
Registos Centrais of each deed or will: 9 euros. -/
inductive OtherInstrument where
  | will | looseInstrument | centralRegistry
  deriving DecidableEq, Repr

def instrumentFee : OtherInstrument → Cents
  | .will => e 150 | .looseInstrument => e 37 | .centralRegistry => e 9

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 2.1, 2.2 e 3 (vigor 2007-01-18). Protest of credit instruments: 9 euros per
instrument; withdrawal of each title before protest: 9 euros; each notification of a registered holder under art. 99 of
the Código do Notariado: 45 euros. -/
inductive ProtestService where
  | protest | withdrawal | holderNotification
  deriving DecidableEq, Repr

def protestFee : ProtestService → Cents
  | .protest => e 9 | .withdrawal => e 9 | .holderNotification => e 45

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 4.1, 4.2 e 4.4 (vigor 2007-01-18). Certificate (22 euros, translation-accuracy
certificates excepted: the caller does not use this for them) or first certificate after a deed (5 euros regardless of
pages), each increased by 50 % when urgency is requested. -/
def certificateFee (firstAfterDeed urgent : Bool) : Cents :=
  let base := if firstAfterDeed then e 5 else e 22
  if urgent then base + base / 2 else base

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 4.5 a 4.7 e 6 (vigor 2007-01-18). Extract for publication: 23 euros; each
page or fraction of uncertified photocopy: 0,50 euros; written information on the protest book: 9 euros per title;
document registration: 29 euros. -/
inductive MiscService where
  | extract | photocopyPage | protestInformation | documentRegistration
  deriving DecidableEq, Repr

def miscFee : MiscService → Cents
  | .extract => e 23 | .photocopyPage => 50 | .protestInformation => e 9 | .documentRegistration => e 29

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 7.1 e 7.2 (vigor 2007-01-18). Acts requested but not performed for reasons
attributable to the parties: 80 % of the emolument of the act (without the n.º 1.2 surcharge); for partition and gift
deeds (including proposal or acceptance of gift) plus half of the n.º 1.2 surcharge. -/
def notPerformedFee (k : DeedKind) (goods : Nat) : Cents :=
  actFee k * 80 / 100 +
    (match k with
     | .gift | .partition => halfReduced (goodsSurcharge k goods)
     | _ => 0)

theorem notPerformed_cheaper_than_performed (k : DeedKind) (g : Nat) (h : g ≤ 16) :
    k = .saleExchange → notPerformedFee k g < deedActFee ⟨k, g, 0⟩ := by
  intro hk; subst hk; decide

theorem notPerformed_partition_example :
    notPerformedFee .partition 4 = e 232 * 80 / 100 + e 100 := by decide

/-- The surcharge of n.º 1.2 never exceeds 800 euros. -/
theorem goodsSurcharge_le (k : DeedKind) (g : Nat) : goodsSurcharge k g ≤ e 800 := by
  unfold goodsSurcharge cmin e; cases k <;> simp <;> split <;> omega

theorem urgent_certificate_dearer (f : Bool) : certificateFee f false < certificateFee f true := by
  cases f <;> decide

end Art20

/-! ## Art. 21 — registo predial -/

namespace Art21

/-- `limit` of n.º 1.2 (30 000 euros) applied to a per-unit surcharge. -/
def cappedAddOn (unit : Cents) (n : Nat) : Cents := cmin (e 30000) (unit * (n : Int))

/-- Facts priced by a single amount (n.os 2.1, 2.7, 2.12, 2.17, 2.18). -/
inductive RegFact where
  | acquisitionAndMortgages | insolvencyOrSeizure | other | annexationOrDetachment | nonFractionation
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.1, 2.7, 2.12, 2.17 e 2.18 (vigor 2026-04-16). Base fee of the registration
of the fact. -/
def baseFee : RegFact → Cents
  | .acquisitionAndMortgages => e 500
  | .insolvencyOrSeizure => e 100
  | .other => e 250
  | .annexationOrDetachment => e 250
  | .nonFractionation => e 125

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 1.2 (vigor 2026-04-16). A fact concerning several properties: whole fee for
the first, plus 50 euros per additional property, up to 30 000 euros of surcharge; for annexation (n.º 2.17) and the burden
of non-fractionation (n.º 2.18) the surcharge is due only from the third property on. -/
def multiPropertyFee (f : RegFact) (properties : Nat) : Cents :=
  let free := match f with
    | .annexationOrDetachment | .nonFractionation => 2
    | _ => 1
  baseFee f + cappedAddOn (e 50) (properties - free)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.15 e 3.2.2 (vigor 2026-04-16). Surcharge of 25 euros per subordinate
description, unit, lot or parcel (constitution of horizontal property, periodic housing right, tourist developments,
land transformation; n.º 3.2.2: created or altered by later acts), capped as in n.º 1.2; not due for mere reproduction of
inscriptions or annotations or mention of reference marks (n.º 3.2.3). -/
def subordinateUnitsAddOn (units : Nat) (mereReproduction : Bool) : Cents :=
  if mereReproduction then 0 else cappedAddOn (e 25) units

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.16 e 2.16.1 (vigor 2026-04-16). Acquisition registration based on
habilitação de herdeiros, partilha of an estate or of conjugal property covering several properties: whole fee (`base`) for
the first property, plus 30 euros per additional property up to the limit of n.º 1.2. -/
def inheritanceAcquisitionFee (base : Cents) (properties : Nat) : Cents :=
  base + cappedAddOn (e 30) (properties - 1)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 2.16.2 (vigor 2026-04-16). Acquisition registrations based on partition of an
estate or of conjugal property requested together: the n.º 2.12 fee, plus 125 euros per registration beyond the first,
plus 30 euros per property beyond the first adjudicated to each partitioner (`propertiesPerPartitioner`). -/
def partitionRegistrationsFee (registrations : Nat) (propertiesPerPartitioner : List Nat) : Cents :=
  baseFee .other + e 125 * ((registrations - 1 : Nat) : Int) +
    e 30 * ((propertiesPerPartitioner.map (· - 1)).foldl (· + ·) 0 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 3.1 e 3.2 (vigor 2026-04-16). Annotation to the description (60 euros) or to
the inscription (100 euros, halved - as a "redução" - for annotations made ex officio and annotations of extinguishing
facts, n.º 3.2.1). -/
def annotationFee (toInscription officiousOrExtinctive : Bool) : Cents :=
  if toInscription then (if officiousOrExtinctive then halfReduced (e 100) else e 100) else e 60

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 4.1 a 4.4 (vigor 2026-04-16). Justification process including all resulting
registrations: 400 euros, or 250 euros if only to cancel burdens or charges; 50 euros per additional property (limit of
n.º 1.2); opposition 100 euros. Whether the cancellation-only reduction also lifts the per-property surcharge is not said;
the surcharge is added in both cases. -/
def justificationFee (cancellationOnly : Bool) (properties : Nat) (oppositions : Nat) : Cents :=
  (if cancellationOnly then e 250 else e 400) + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 5.1 a 5.3 (vigor 2026-04-16). Rectification process including all resulting
registrations: 250 euros, 50 euros per additional property (limit of n.º 1.2), opposition 100 euros. -/
def rectificationFee (properties : Nat) (oppositions : Nat) : Cents :=
  e 250 + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 5.5 (vigor 2026-04-16). Rectification under arts. 124 and 125 of the Código
do Registo Predial: the emoluments of the registration acts performed as a result (an input). -/
def rectificationUnderArt124Fee (resultingActsFees : Cents) : Cents := resultingActsFees

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 6 (vigor 2026-04-16). Urgency: the emolument of the act is due again. -/
def urgencyFee (urgent : Bool) (actFee : Cents) : Cents := urgentFee urgent actFee

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 11 e 11.1 (vigor 2026-04-16). Withdrawal: 20 euros; 100 euros for withdrawal
of a justification or rectification process other than under arts. 124 and 125 of the Código do Registo Predial. -/
def withdrawalFee (justificationOrRectification under124or125 : Bool) : Cents :=
  if justificationOrRectification && !under124or125 then e 100 else e 20

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 12 e 12.1 (vigor 2026-04-16). Refusal: 50 euros, except in the cases of
art. 73 n.º 8 of the Código do Registo Predial; if the emolument of the act is lower, that emolument is due instead. -/
def refusalFee (art73n8 : Bool) (actEmolument : Cents) : Cents :=
  if art73n8 then 0 else cmin (e 50) actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 4.5 e 5.4 (vigor 2026-04-16). Liminar rejection of a justification or
rectification: the amount charged is refunded except an amount equal to the refusal fee. -/
def liminarRefund (charged : Cents) : Cents := charged - refusalFee false charged

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 13 (vigor 2026-04-16). Ex officio supplying of deficiencies under art. 73
n.os 2, 3, 7 or 8 of the Código do Registo Predial: 30 euros. -/
def officiousSupplyFee : Cents := e 30

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 18.1 a 18.3 (vigor 2026-04-16). Deposit of documents on predialonline: 20
euros for authenticated private documents titling registrable acts and for documents with creditor's consent to cancel a
mortgage; 15 euros for a document deposited later to be associated with an earlier deposit. -/
inductive Deposit where
  | authenticatedDocument | mortgageCancellationConsent | laterAssociation
  deriving DecidableEq, Repr

def depositFee : Deposit → Cents
  | .authenticatedDocument => e 20 | .mortgageCancellationConsent => e 20 | .laterAssociation => e 15

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 19.1 e 19.2 (vigor 2026-04-16). Renewal of the access code: 5 euros online,
10 euros verbally at a registry service. -/
def codeRenewalFee (online : Bool) : Cents := if online then e 5 else e 10

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 21 (vigor 2026-04-16). Extraordinary procedure for regularising the registry
situation of property of the State, public institutes, autonomous regions and local authorities: 550 euros. -/
def stateRegularisationFee : Cents := e 550

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 22 (vigor 2026-04-16). Special justification procedure including all resulting
registrations: 200 euros, 50 euros per additional property (limit of n.º 1.2), opposition 100 euros; on liminar rejection
the amount charged is refunded except a value equal to the refusal fee (`liminarRefund`). -/
def specialJustificationFee (properties oppositions : Nat) : Cents :=
  e 200 + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 23 (vigor 2026-04-16). Special registration procedure including all resulting
registrations: 250 euros, 50 euros per additional property (limit of n.º 1.2); ex officio supplying of deficiencies 30
euros; if declared ended the amount charged is refunded except a value equal to the refusal fee (`liminarRefund`). -/
def specialRegistrationFee (properties : Nat) : Cents := e 250 + cappedAddOn (e 50) (properties - 1)

theorem addOn_le (u : Cents) (n : Nat) : cappedAddOn u n ≤ e 30000 := by
  unfold cappedAddOn cmin e; split <;> omega

theorem multiProperty_one_is_base (f : RegFact) : multiPropertyFee f 1 = baseFee f := by
  cases f <;> simp [multiPropertyFee, cappedAddOn, cmin, e]

/-- Annexation: the first two properties are free of surcharge, a third costs 50 euros more. -/
theorem annexation_third_property :
    multiPropertyFee .annexationOrDetachment 2 = e 250 ∧ multiPropertyFee .annexationOrDetachment 3 = e 300 := by
  decide

theorem refusal_never_above_act (art : Bool) (a : Cents) (h : 0 ≤ a) : refusalFee art a ≤ cmax (e 50) a := by
  unfold refusalFee cmin cmax e; split <;> split <;> split <;> omega

theorem refusal_at_most_fifty (art : Bool) (a : Cents) : refusalFee art a ≤ e 50 := by
  unfold refusalFee cmin e; split <;> split <;> omega

/-- When the justification fee is refunded on liminar rejection, the registry keeps exactly 50 euros. -/
theorem liminarRefund_keeps_fifty : e 400 - liminarRefund (e 400) = e 50 := by decide

/-- The annotation reduced to half is dearer than nothing and cheaper than the full fee. -/
theorem annotation_halving : annotationFee true true < annotationFee true false := by decide

/-- The extinguishing-fact half applies only to the 100-euro annotation fee, not to the subordinate-unit surcharge. -/
theorem unit_surcharge_independent_of_halving :
    subordinateUnitsAddOn 10 false = e 250 ∧ annotationFee true true = e 50 := by decide

end Art21

/-! ## Art. 22 — registo comercial -/

namespace Art22

/-- Inscriptions and annotations of art. 69 n.º 1 of the Código do Registo Comercial (n.º 2). -/
inductive Fact where
  | companyConstitution | statuteChange | statuteChangeWithCapital | mergerProjectDeposit | mergerInscription
  | dissolution | officersAppointment | shareRegistration | permanentRepresentation | otherInscription
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 2.1, 2.4, 2.4.1, 2.5.1, 2.5.2, 2.6 a 2.10 (vigor 2024-01-04). Fee of each
inscription or annotation of n.º 2. -/
def factFee : Fact → Cents
  | .companyConstitution => e 360
  | .statuteChange => e 200
  | .statuteChangeWithCapital => e 225
  | .mergerProjectDeposit => e 120
  | .mergerInscription => e 225
  | .dissolution => e 200
  | .officersAppointment => e 175
  | .shareRegistration => e 130
  | .permanentRepresentation => e 200
  | .otherInscription => e 200

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 2.11 (vigor 2024-01-04). One request covering several facts: the highest of
the fees plus 50 % of the fee of each of the others. -/
def multiFactFee (fees : List Cents) : Cents :=
  let top := fees.foldl cmax 0
  let total := fees.foldl (· + ·) 0
  top + (total - top) / 2

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 3, 4, 4.1 (vigor 2024-01-04). Registration by simple deposit: 100 euros,
except registration of accounts (`none`: no fee is fixed by this article); annotation to an inscription: 80 euros, or 100
euros for the registration of cessation of functions of officers, representatives, liquidators, insolvency administrators,
statutory auditors and judicial administrators. -/
def depositFee (isAccounts : Bool) : Option Cents := if isAccounts then none else some (e 100)

def annotationFee (cessationOfFunctions : Bool) : Cents := if cessationOfFunctions then e 100 else e 80

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 5.1, 5.2, 6, 6.1, 6.3 (vigor 2024-01-04). Justification process 200 euros
(simplified 150 euros); rectification under arts. 85 and 86 of the Código do Registo Comercial costs the emoluments of the
resulting registration acts, up to 250 euros; any other rectification 250 euros; opposition 100 euros. -/
def justificationFee (simplified : Bool) : Cents := if simplified then e 150 else e 200

def rectificationUnderArt85Fee (resultingActsFees : Cents) : Cents := cmin (e 250) resultingActsFees

def rectificationOtherFee : Cents := e 250

def oppositionFee : Cents := e 100

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 6.2 (vigor 2024-01-04). On liminar rejection the amount charged is refunded
except a value equal to the refusal fee (50 euros or, if lower, the emolument of the act). -/
def refusalFee (art52n6 : Bool) (actEmolument : Cents) : Cents :=
  if art52n6 then 0 else cmin (e 50) actEmolument

def liminarRefund (charged : Cents) : Cents := charged - refusalFee false charged

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 7 a 9 (vigor 2024-01-04). Administrative procedure of dissolution or of
liquidation of commercial entities: 350 euros, increased by 50 % when started ex officio; special procedure of immediate
extinction: 300 euros. -/
def administrativeProcedureFee (ex_officio : Bool) : Cents := if ex_officio then e 350 + e 350 / 2 else e 350

def immediateExtinctionFee : Cents := e 300

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 10 a 12 (vigor 2024-01-04). Urgency: the emolument of the act again;
withdrawal 20 euros; refusal 50 euros (not in the case of art. 52 n.º 6 of the Código do Registo Comercial). -/
def urgencyFee (urgent : Bool) (actFee : Cents) : Cents := urgentFee urgent actFee

def withdrawalFee : Cents := e 20

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 13.1 a 13.3, 13.6 a 13.8 (vigor 2024-01-04). Negative certificate 20 euros;
certificate or photocopy of registry acts 30 euros; confirmation of the content of a certificate 10 euros; certificate of
the constitutive act and statutes of an immediate association 15 euros; written information 11 euros; uncertified
photocopy 1 euro per page. -/
inductive Certificate where
  | negative | registryActs | confirmation | immediateAssociation | writtenInformation
  deriving DecidableEq, Repr

def certificateFee : Certificate → Cents
  | .negative => e 20 | .registryActs => e 30 | .confirmation => e 10
  | .immediateAssociation => e 15 | .writtenInformation => e 11

def photocopyFee (pages : Nat) : Cents := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.4 (vigor 2024-01-04). Subscription to the service of art. 75 n.º 5 of the
Código do Registo Comercial: 25, 40, 60 or 70 euros for one, two, three or four years (`none` for other durations). -/
def subscriptionFee (years : Nat) : Option Cents :=
  match years with
  | 1 => some (e 25) | 2 => some (e 40) | 3 => some (e 60) | 4 => some (e 70) | _ => none

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 13.5 e 13.5.1 (vigor 2024-01-04). Certificate or photocopy of documents: 30
euros up to 10 pages, plus 1 euro per page more, the surcharge capped at 150 euros. -/
def documentCertificateFee (pages : Nat) : Cents :=
  e 30 + cmin (e 150) (e 1 * ((pages - 10 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.9 (vigor 2024-01-04). A fee for a certificate or photocopy collected when
requested is refunded if its issue is refused. -/
def certificateRefund (collectedAtRequest refused : Bool) (fee : Cents) : Cents :=
  if collectedAtRequest && refused then fee else 0

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.10 (vigor 2024-01-04). Non-certified information on the European
e-Justice Portal: 5 euros (registration data), 8 euros (updated articles of association), 5 euros (annual accounts), 10
euros (any other registered fact or filed document). -/
inductive PortalInfo where
  | registration | articles | accounts | other
  deriving DecidableEq, Repr

def portalFee : PortalInfo → Cents
  | .registration => e 5 | .articles => e 8 | .accounts => e 5 | .other => e 10

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 14, 16 a 21 (vigor 2024-01-04). Appointment of auditors and statutory auditors:
120 euros per appointment; removal and appointment of liquidators (art. 151 n.os 3, 4 CSC): 150; certificates of arts. 36-A,
74-A, 74-B, 74-C CRCom: 250; notification procedure of art. 36-B: 150; registration by deposit requested at the registry
(art. 29-A): 150; company's opposition to registration by deposit: 150; ex officio supply of deficiencies (art. 52 n.os 2, 3
or 5): 30. -/
inductive Procedure where
  | auditorAppointment | liquidatorRemoval | specialCertificates | notification | depositRequest
  | depositOpposition | officiousSupply
  deriving DecidableEq, Repr

def procedureFee : Procedure → Cents
  | .auditorAppointment => e 120 | .liquidatorRemoval => e 150 | .specialCertificates => e 250
  | .notification => e 150 | .depositRequest => e 150 | .depositOpposition => e 150 | .officiousSupply => e 30

theorem multiFact_two (a b : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    multiFactFee [a, b] = cmax a b + (cmin a b) / 2 := by
  simp [multiFactFee, List.foldl, cmax, cmin]
  split <;> split <;> omega

/-- Two facts always cost less than the sum of their separate fees (the discount) but at least the larger. -/
theorem multiFact_two_between (a b : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    cmax a b ≤ multiFactFee [a, b] ∧ multiFactFee [a, b] ≤ a + b := by
  rw [multiFact_two a b ha hb]
  unfold cmax cmin
  split <;> split <;> omega

/-- Constitution plus appointment of officers requested together: 360 + 50 % of 175 euros. -/
theorem constitution_with_officers :
    multiFactFee [factFee .companyConstitution, factFee .officersAppointment] = e 360 + 8750 := by decide

/-- Ex officio administrative procedures cost 525 euros. -/
theorem ex_officio_525 : administrativeProcedureFee true = e 525 := by decide

theorem annotation_cessation_dearer : annotationFee false < annotationFee true := by decide

theorem accounts_deposit_unpriced : depositFee true = none := rfl

end Art22

/-! ## Art. 23 — Registo Nacional de Pessoas Colectivas -/

namespace Art23

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 2.1 a 2.3 e 2.7 (vigor 2015-11-01). Certificate of admissibility of firm or
denomination: 75 euros per request (urgency: the value of the act again); 15 euros for invalidation of the certificate;
communication of a trade name 60 euros. -/
def certificateRequestFee (urgent : Bool) : Cents := urgentFee urgent (e 75)

def invalidationFee : Cents := e 15

def tradeNameFee : Cents := e 60

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 2.4 e 2.5 (vigor 2015-11-01). Withdrawal of the request, or its rejection,
gives no refund. -/
def certificateRefund (_withdrawnOrRejected : Bool) : Cents := 0

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 2.6 (vigor 2015-11-01). After a rejection (n.º 2.5) the amount paid may be
transferred, once only, to a new request of the same applicant filed within at most 10 working days. -/
def paymentTransferable (rejected alreadyTransferred sameApplicant : Bool) (workingDaysToNewRequest : Nat) : Bool :=
  rejected && !alreadyTransferred && sameApplicant && decide (workingDaysToNewRequest ≤ 10)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 3 (vigor 2015-11-01). Inscription in the central file of legal persons: 20 euros
for entities subject to commercial registration; 50 euros for others, and for tax identification of foreign legal persons
not habitually active in Portugal, its alteration or cancellation. -/
def fcpcFee (subjectToCommercialRegistry : Bool) : Cents := if subjectToCommercialRegistry then e 20 else e 50

/-- Registry of religious legal persons and canonical legal persons (n.º 6). -/
inductive ReligiousAct where
  | inscription | cancellationAnnotation | otherAnnotation | withdrawalOfInscription
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 6.1 a 6.6 (vigor 2015-11-01). Inscription 60 euros, cancellation annotation 40,
other annotations 25, withdrawal of the inscription request 60; urgency the value of the act again; plus the n.º 3.1 fee
(20 euros) when due. -/
def religiousFee (a : ReligiousAct) (urgent fcpcDue : Bool) : Cents :=
  urgentFee urgent (match a with
    | .inscription => e 60 | .cancellationAnnotation => e 40 | .otherAnnotation => e 25
    | .withdrawalOfInscription => e 60) + (if fcpcDue then e 20 else 0)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 7.1, 7.2 e 7.5 (vigor 2015-11-01). Certificate or copy of computer registry and
documents: 10 euros, 5 euros when requested by religious legal persons; written information 5,50 euros. -/
def certificateFee (religiousRequester : Bool) : Cents := if religiousRequester then e 5 else e 10

def writtenInformationFee : Cents := 550

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 8.1.1.1 (vigor 2015-11-01). Online consultation of the FCPC database: monthly
subscription of 600 euros including up to 100 useful accesses (the text prices no further accesses). -/
def onlineSubscriptionFee (months : Nat) : Cents := e 600 * (months : Int)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.2.1, 8.2.2 e 8.2.3.1 (vigor 2015-11-01). Whole copy of the file 10 000 euros;
monthly update 600 euros; partial electronic copy up to 1000 records 1000 euros. -/
inductive Copy where
  | wholeFile | monthlyUpdate | partialElectronicUpTo1000
  deriving DecidableEq, Repr

def copyFee : Copy → Cents
  | .wholeFile => e 10000 | .monthlyUpdate => e 600 | .partialElectronicUpTo1000 => e 1000

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.3.1 e 8.3.2 (vigor 2015-11-01). Partial paper copy: 1500 euros up to 1000
records, plus 750 euros for each additional 1000 records or fraction. -/
def paperCopyFee (records : Nat) : Cents :=
  e 1500 + e 750 * (ceilDiv (records - 1000) 1000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.4.1 e 8.4.2 (vigor 2015-11-01). Statistical information: 500 euros national
level, 150 euros municipal level. -/
def statisticsFee (national : Bool) : Cents := if national then e 500 else e 150

theorem paperCopy_boundary : paperCopyFee 1000 = e 1500 ∧ paperCopyFee 1001 = e 2250 := by decide

theorem paperCopy_monotone (a b : Nat) (h : a ≤ b) : paperCopyFee a ≤ paperCopyFee b := by
  unfold paperCopyFee ceilDiv e
  have : (a - 1000 + 1000 - 1) / 1000 ≤ (b - 1000 + 1000 - 1) / 1000 := by omega
  omega

theorem transfer_only_once : paymentTransferable true true true 3 = false := by decide

theorem transfer_deadline : paymentTransferable true false true 10 = true ∧ paymentTransferable true false true 11 = false := by
  decide

end Art23

/-! ## Art. 24 — registo de navios -/

namespace Art24

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 1.1, 2.1 a 2.5, 3.1, 3.2 (vigor 2015-11-01). Fee per act: registration of a ship
50 euros; inscriptions 150, or 100 for mortgage, consignment of income, seizure, arrest, inventory, unspecified injunctions
and financial leasing; each earlier acquisition inscription 80; each inscription transcribed on change of capitania 60; the
fact of art. 89 f) of DL 42 645 60; annotation of cancellation 80; other annotation 50. -/
inductive Act where
  | matricula | inscription | inscriptionSpecial | priorAcquisition | transcribedInscription | art89f
  | cancellationAnnotation | otherAnnotation
  deriving DecidableEq, Repr

def actFee : Act → Cents
  | .matricula => e 50 | .inscription => e 150 | .inscriptionSpecial => e 100 | .priorAcquisition => e 80
  | .transcribedInscription => e 60 | .art89f => e 60 | .cancellationAnnotation => e 80 | .otherAnnotation => e 50

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 2.6 (vigor 2015-11-01). A fact concerning several ships: whole fee for the
first, plus 50 % of the registration emolument for each ship more, the surcharge capped at 5000 euros. -/
def multiShipFee (a : Act) (ships : Nat) : Cents :=
  actFee a + cmin (e 5000) (actFee a / 2 * ((ships - 1 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 4, 5 e 6 (vigor 2015-11-01). Urgency: the emolument of the act again;
withdrawal of the registration request 20 euros; refusal 50 euros. -/
def urgencyFee (urgent : Bool) (actEmolument : Cents) : Cents := urgentFee urgent actEmolument

def withdrawalFee : Cents := e 20

def refusalFee : Cents := e 50

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.1 a 7.2.2 (vigor 2015-11-01). Negative certificate 20 euros; certificate or
photocopy of registry acts 20 euros for one ship plus 10 euros for each ship more. -/
def negativeCertificateFee : Cents := e 20

def registryActsCertificateFee (ships : Nat) : Cents := e 20 + e 10 * ((ships - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.3.1 e 7.3.2 (vigor 2015-11-01). Certificate or photocopy of documents: 20
euros up to nine pages, plus 1 euro for each page from the tenth. -/
def documentCertificateFee (pages : Nat) : Cents := e 20 + e 1 * ((pages - 9 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 7.4 (vigor 2015-11-01). Confirmation of the content of a certificate or
photocopy: the emolument of its issue, reduced to half (rounded to the euro, art. 25 n.º 14). -/
def confirmationFee (issueFee : Cents) : Cents := halfReduced issueFee

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.5.1, 7.5.2 e 7.6 (vigor 2015-11-01). Written information: 11 euros for one
ship plus 11 euros for each ship more, the surcharge capped at 800 euros; uncertified photocopy 1 euro per page. -/
def writtenInformationFee (ships : Nat) : Cents := e 11 + cmin (e 800) (e 11 * ((ships - 1 : Nat) : Int))

def photocopyFee (pages : Nat) : Cents := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 7.7 (vigor 2015-11-01). Fee of a certificate or photocopy collected at the
request is refunded if its issue is refused. -/
def certificateRefund (collectedAtRequest refused : Bool) (fee : Cents) : Cents :=
  if collectedAtRequest && refused then fee else 0

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 8 (vigor 2015-11-01). Ex officio supplying of deficiencies under art. 73 n.os
2, 3 or 7 of the Código do Registo Predial: 30 euros. -/
def officiousSupplyFee : Cents := e 30

theorem multiShip_cap (a : Act) (n : Nat) : multiShipFee a n ≤ actFee a + e 5000 := by
  unfold multiShipFee cmin e; split <;> omega

/-- A certificate of documents of exactly nine pages costs the base fee; the tenth page already costs 1 euro more
(here the tenth page is itself "a mais"), unlike art. 18 n.º 7.1.1.1 where ten pages are still included. -/
theorem docs_tenth_page : documentCertificateFee 9 = e 20 ∧ documentCertificateFee 10 = e 21 := by decide

/-- With an odd emolument the rounding of art. 25 n.º 14 matters: half of 21 euros is 10,50, rounded up to 11. -/
theorem confirmation_rounds_up : confirmationFee (e 21) = e 11 := by decide

theorem confirmation_le_issue (f : Cents) (h : 0 ≤ f) : confirmationFee f ≤ f := by
  unfold confirmationFee halfReduced roundEuro; omega

end Art24

/-! ## Art. 25 — registo de automóveis -/

namespace Art25

/-- Vehicle class: ordinary, or moped/motorcycle/tricycle/quadricycle up to 50 cm³ (n.º 1.6). -/
inductive VehicleClass where
  | ordinary | light
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.1 a 1.3 e 1.5 a 1.6.2 (vigor 1900-01-01). Fee of a vehicle registration:
initial registration (first plate assigned in the previous 60 days) 55 euros (light: 20); subsequent 65 euros (light:
30); property acquired by resale from a dealer whose main activity is buying and selling vehicles for resale, within 180
days after the dealer's acquisition: 30 euros; change of name, firm, residence or seat: 35 euros. For light vehicles
n.º 1.6 is read as prevailing over n.º 1.5 (see `light_nameChange_readings_differ`). -/
def registrationFee (cls : VehicleClass) (initialWithin60Days nameOrResidenceChange : Bool)
    (resaleByDealer : Bool) (daysSinceDealerAcquisition : Nat) : Cents :=
  match cls with
  | .light => if initialWithin60Days then e 20 else e 30
  | .ordinary =>
    if nameOrResidenceChange then e 35
    else if initialWithin60Days then e 55
    else if resaleByDealer && decide (daysSinceDealerAcquisition ≤ 180) then e 30
    else e 65

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.5 e 1.6 (vigor 1900-01-01). Alternative reading: n.º 1.5 (name change
35 euros) prevails over n.º 1.6.2 also for light vehicles. -/
def registrationFeeNameFirst (cls : VehicleClass) (initialWithin60Days nameOrResidenceChange : Bool)
    (resaleByDealer : Bool) (days : Nat) : Cents :=
  if nameOrResidenceChange then e 35 else registrationFee cls initialWithin60Days false resaleByDealer days

theorem light_nameChange_readings_differ :
    registrationFee .light false true false 0 ≠ registrationFeeNameFirst .light false true false 0 := by decide

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.4 (vigor 1900-01-01). The buyer owes the dealer the emolument the dealer
paid for the registration in the dealer's favour under n.º 1.2 (65 euros). -/
def dealerReimbursement : Cents := e 65

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.7 (vigor 1900-01-01). Reservation of property, or its cancellation: 50 % of
the subsequent registration fee (n.os 1.2, 1.3 or 1.6.2); read as a fraction, not a "redução". -/
def reservationFee (subsequentFee : Cents) : Cents := subsequentFee / 2

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.8 e 1.9 (vigor 1900-01-01). Registration requested late: an amount equal
to the emolument is added; several vehicles: 50 % of the emolument for each vehicle after the first. -/
def lateAndMultiFee (emolument : Cents) (late : Bool) (vehicles : Nat) : Cents :=
  (if late then 2 * emolument else emolument) + emolument / 2 * ((vehicles - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.10, 1.11 e 1.11.1 (vigor 1900-01-01). Withdrawal 20 euros, refusal 25
euros; if the emolument of the requested act is lower, that emolument is due instead. -/
def withdrawalFee (actEmolument : Cents) : Cents := cmin (e 20) actEmolument

def refusalFee (actEmolument : Cents) : Cents := cmin (e 25) actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.12 (vigor 1900-01-01). Ex officio supplying of deficiencies under art. 42-A
n.os 2 and 3 of Decreto 55/75: 10 euros. -/
def officiousSupplyFee : Cents := e 10

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 2.1 a 2.4.2 (vigor 1900-01-01). Certificate or photocopy with certification of
another fact 17 euros; confirmation of content: the emolument of the issue reduced to half (rounded to the euro,
n.º 14); second copy or replacement of a registration certificate 30 euros; written information on the current registered
owner and charges 5 euros, on previous owners 7 euros. -/
def certificationFee : Cents := e 17

def certificateConfirmationFee (issueFee : Cents) : Cents := halfReduced issueFee

def registrationCertificateCopyFee : Cents := e 30

def informationFee (previousOwners : Bool) : Cents := if previousOwners then e 7 else e 5

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Urgency: the emolument of the act again. -/
def urgencyFee (urgent : Bool) (actEmolument : Cents) : Cents := urgentFee urgent actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.1.1 e 5.2.1 (vigor 1900-01-01). Typical information for scientific or
statistical research: 100 euros per set of 500 000 plates or part on paper, 50 euros electronically. -/
def researchInformationFee (paper : Bool) (plates : Nat) : Cents :=
  (if paper then e 100 else e 50) * (ceilDiv plates 500000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.3.1 e 5.3.2 (vigor 1900-01-01). Electronic access: monthly subscription of
150 euros, compulsorily for at least six months, plus per access in the month: 1 euro up to 1000 accesses, 0,90 from 1001
to 5000, 0,80 from 5001 to 50 000, 0,50 from 50 001 to 100 000, 0,30 above 100 000. Read marginally: each access is priced
by its own ordinal number. -/
def accessFee (accesses : Nat) : Cents :=
  100 * (min accesses 1000 : Nat) + 90 * (min accesses 5000 - min accesses 1000 : Nat)
    + 80 * (min accesses 50000 - min accesses 5000 : Nat) + 50 * (min accesses 100000 - min accesses 50000 : Nat)
    + 30 * (accesses - min accesses 100000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 5.3.2 (vigor 1900-01-01). Alternative reading: all accesses of the month are
charged at the price of the bracket their total falls in. -/
def accessFeeBracket (accesses : Nat) : Cents :=
  (accesses : Int) * (if accesses ≤ 1000 then 100 else if accesses ≤ 5000 then 90 else if accesses ≤ 50000 then 80
    else if accesses ≤ 100000 then 50 else 30)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 5.3.1 (vigor 1900-01-01). Commitment of a subscription of `months` months,
at least six. -/
def subscriptionCommitment (months : Nat) : Cents := e 150 * ((if months < 6 then 6 else months : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.4.1, 5.5.1 e 5.6 (vigor 1900-01-01). Partial copies of the database:
electronic 300 euros per set of 500 plates or part, paper 2000 euros per set; information needing special computing: the
effective cost plus 10 %. -/
def partialCopyFee (paper : Bool) (plates : Nat) : Cents :=
  (if paper then e 2000 else e 300) * (ceilDiv plates 500 : Nat)

def specialInformationFee (effectiveCost : Cents) : Cents := effectiveCost + effectiveCost / 10

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 6 e 7 (vigor 1900-01-01). Justification process 100 euros; instruction and
decision of the special rectification process 125 euros. -/
def justificationFee : Cents := e 100

def rectificationFee : Cents := e 125

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 14 (vigor 1900-01-01). Amounts resulting from emolumentary reductions are
rounded to the nearest euro, an exact half rounding up. -/
def reducedAmountRounded (x : Cents) : Cents := roundEuro x

theorem accessFee_monotone (a b : Nat) (h : a ≤ b) : accessFee a ≤ accessFee b := by
  unfold accessFee; omega

theorem accessFee_bracket_not_monotone : accessFeeBracket 1001 < accessFeeBracket 1000 := by decide

theorem accessFee_1000_1001 : accessFee 1000 = 100000 ∧ accessFee 1001 = 100090 := by decide

theorem rounding_half_up : reducedAmountRounded 1050 = 1100 ∧ reducedAmountRounded 1049 = 1000 := by decide

/-- The confirmation of a 17-euro certificate: half is 8,50 euros, rounded up to 9. -/
theorem confirmation_17 : certificateConfirmationFee (e 17) = e 9 := by decide

/-- The reservation fee for an ordinary subsequent registration is not rounded: 32,50 euros. -/
theorem reservation_ordinary : reservationFee (e 65) = 3250 := by decide

theorem dealer_resale_cheaper :
    registrationFee .ordinary false false true 180 = e 30 ∧ registrationFee .ordinary false false true 181 = e 65 := by
  decide

theorem refusal_le (a : Cents) : refusalFee a ≤ e 25 := by unfold refusalFee cmin e; split <;> omega

theorem initial_cheaper_than_subsequent (c : VehicleClass) :
    registrationFee c true false false 0 < registrationFee c false false false 0 := by cases c <;> decide

end Art25

end Law.Acts.DL_322_A_2001.P001
