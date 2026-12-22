import Law.Common

/-!
# DL 322-A/2001 (Regulamento Emolumentar dos Registos e Notariado, anexo) — batch 002

## Articles formalized
27 (emolumentos comuns), 27-A (procedimento especial de transmissão, oneração e registo de
imóveis), 27-C (registo de fundações), 28 (isenções ou reduções emolumentares).
(The DB text of art. 28 ends with fragments of DL 275/1993; they belong to another act and are not modelled here.)

Units: money in cents (`Cents`), "euros" of the statute times 100. Percentages are plain integers (15 means 15 %).
Where the statute reduces an amount by a fraction or percentage and says nothing about rounding, the reduction
is computed with integer (floor) division of the *reduction*; the statute does not say how to round.

## Modelling choices and readings
* Art. 27 n.º 1.1.2/1.1.3: "até sete folhas" are included in the base price; each sheet above seven pays the extra price.
* Art. 27 n.º 3.5: the split two thirds / one third is computed on the fee minus the publication fee when the fee
  includes the publication (n.º 3.4: companies and cooperatives); for associations n.º 3.4 says the publication is
  not included, so nothing is deducted. The RNPC third is the floor of a third, the conservatória gets the rest.
* Art. 27 n.º 5.1 and 5.1.1: read as alternatives (the specific fee for appeals against a "conta" or a refusal of a
  certidão replaces the general one). n.º 5.3 only makes sense for both fees at once under the other reading
  (cumulative); `appealNetPaidCumulative` shows that reading and `appeal_readings_differ` where they differ.
* Art. 27 n.º 9.2: "até ao limite de 150 euros" is read as a cap on the surcharge for extra pages
  (`copyFee`); `copyFeeTotalCap` is the reading where 150 euros caps the whole fee.
* Art. 27 n.º 7.5/7.6: one mandante and one mandatário are included; each further mandante or mandatário pays.
* Art. 27-A n.º 4: "um terço do emolumento previsto" is read as one third of the whole emolument the procedure
  would have cost (n.os 1/2 with the surcharges of n.os 1.1, 3, 3.1 and 7).
* Art. 27-A n.º 1 vs 2: n.º 2 (only one fact registered) is read as the exception to n.º 1 ("independentemente do
  número de atos"), and n.º 1.1 (permuta with mortgage) as a surcharge on n.º 1 only.
* Art. 27-A n.º 7.1: for a permuta the surcharge per extra property counts only from the third property.
* Art. 27-C n.º 4: urgency costs "o valor do emolumento correspondente ao ato", i.e. doubles the registration fee.
* Art. 28 n.º 1: the reduction table is expressed in 24ths (3/4 = 18/24, 2/3 = 16/24, 1/2 = 12/24, 1/3 = 8/24,
  1/4 = 6/24, 1/8 = 3/24). Values above 80 000 euros get no reduction. The benefit applies to deeds of sale, gift and
  partition mortis causa of rustic property (n.º 1), and (n.º 4, 6, 7) to the purchase of urban or rustic property
  for own permanent housing; an isolated undivided share of an urban property only if the buyer ends with the whole
  ownership (n.º 6). n.º 7 (ownership and usufruct acquired together) is modelled as an extra route.
* Art. 28 n.º 33.2: "o seu valor patrimonial, o valor declarado ou aquele que as partes lhe atribuírem se for
  superior" is read as the maximum of the three.
* Art. 28 n.º 35/36: "no prazo de seis meses" is counted from the acquisition date (the text does not say from what).
* Art. 28 n.º 37 a): "idade igual ou inferior a 35 anos" is the number of completed years on the transmission date;
  the limit of the 4th bracket of CIMT art. 17 n.º 1 a) is a parameter (not in the text). "Primeira aquisição" is an
  input `firstOnerousAcquisition` (open-textured). n.º 38: "à data da transmissão ou nos três anos anteriores" is read
  as: some holding interval intersects [transfer date minus three years, transfer date].
* Art. 28 n.º 39: "proporcionalmente" is computed with weights per acquirer (equal weights = by head count,
  quotas = by share); the text does not say which. n.º 41 is a fixed half of the n.º 40 reduction.
* Facts left to judgment are Boolean inputs ("habitação própria e permanente", "exclusivamente a habitação",
  whether an act is "exigido para execução de plano de insolvência", etc.).

## Findings
* `municipal_gap_at_50000`: art. 28 n.º 10.2 covers «mais de 10000 e menos de 50000 eleitores» and
  n.º 10.3 «mais de 50000 e menos de 100000 eleitores»; a municipality with exactly 50 000 voters
  falls in neither (n.º 10.1 is «10000 ou menos eleitores», so the text does include an end where
  it means to). No other rule of the regulation gives it a reduction, and a purposive reading
  would have to choose one of the two against the words. The gap is only at that exact value, and
  it is in the wording in force since 2026-04-16.

## Left out
N.os 11-17, 19-20, 22-24, 29-30 of art. 28 are revoked; art. 27 n.os 1.1.1, 2, 8.3 and art. 27-A
n.º 11 are revoked. Art. 27 n.º 10.3 (grouped invoicing) and 27-A n.º 10 (single value including
personal emoluments) are bookkeeping rules without a decidable condition beyond what is stated in
the docstrings. The emoluments of other articles that art. 28 reduces (arts. 18, 21, 22, 25) are
inputs, not modelled.
-/

namespace Law.Acts.DL_322_A_2001.P002

open Law

/-- Money in cents: written as `Int` itself (same as `Law.Cents`) so that `omega` sees through it. -/
local notation "Cents" => Int

/-- Minimum of two amounts (written with `if` so that `omega` can reason about it). -/
def cmin (a b : Int) : Int := if a ≤ b then a else b

/-- Maximum of two amounts. -/
def cmax (a b : Int) : Int := if a ≤ b then b else a

/-! ## Art. 27 — Emolumentos comuns -/

/-- Where a fax is addressed (art. 27 n.º 1.1.2.1 to 1.1.2.3). -/
inductive FaxDestination where
  | domestic | consularEurope | consularOutsideEurope
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 1.1.2 (vigor 2024-04-04). Fixed fee for a fax document up to seven sheets:
5 euros (continente/Regiões Autónomas), 20 euros (consulates in Europe), 50 euros (consulates outside Europe). -/
def faxBase : FaxDestination → Cents
  | .domestic => 500
  | .consularEurope => 2000
  | .consularOutsideEurope => 5000

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 1.1.3 (vigor 2024-04-04). Extra fee per sheet beyond the seventh:
0,50 / 2,50 / 7,50 euros respectively. -/
def faxExtraSheet : FaxDestination → Cents
  | .domestic => 50
  | .consularEurope => 250
  | .consularOutsideEurope => 750

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 1.1.2 e 1.1.3 (vigor 2024-04-04). Total fax fee for a document with
`sheets` sheets (request and reply and any certification/closing sheet included): base up to seven sheets, plus the
extra fee for each sheet above seven. -/
def faxEmolument (d : FaxDestination) (sheets : Nat) : Cents :=
  faxBase d + faxExtraSheet d * ((sheets - 7 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 1.3 (vigor 2024-04-04). If the request is not satisfied through the fault
of the services, the user is refunded what was paid. -/
def faxRefund (notSatisfiedByFaultOfServices : Bool) (paid : Cents) : Cents :=
  if notSatisfiedByFaultOfServices then paid else 0

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 1.2 (vigor 2024-04-04). The fax request replaces the legal model of the
certidão request provided it contains all the elements of the model. -/
def faxRequestReplacesModel (containsAllModelElements : Bool) : Prop :=
  containsAllModelElements = true

/-- The special regimes of art. 27 n.os 3 and 4. -/
inductive ImmediateRegime where
  | companyImmediate | associationImmediate | cooperativeImmediate
  | companyOnlineStandardModel | companyOnlineOwnText | permanentRepresentation
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 3.1, 3.2, 3.3, 3.6, 3.7 e 4.1 (vigor 2024-04-04). Single fee of each
special regime: 360 (companies), 300 (associations), 360 (cooperatives), 220 (online company, approved model),
360 (online company, own text), 200 (permanent representations) euros. -/
def regimeFee : ImmediateRegime → Cents
  | .companyImmediate => 36000
  | .associationImmediate => 30000
  | .cooperativeImmediate => 36000
  | .companyOnlineStandardModel => 22000
  | .companyOnlineOwnText => 36000
  | .permanentRepresentation => 20000

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 3.4, 3.8 e 4.2 (vigor 2024-04-04). Whether the single fee includes the
mandatory publication cost: yes for companies, cooperatives, online companies and permanent representations; no for
associations (n.º 3.4 only mentions it for n.os 3.1 and 3.3). -/
def regimeIncludesPublication : ImmediateRegime → Bool
  | .associationImmediate => false
  | _ => true

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 3.5 (vigor 2024-04-04). The fee of n.os 3.1, 3.2 and 3.3, minus the
publication fee when included, is shared two thirds to the conservatória do registo comercial and one third to the
RNPC. Returns `none` for the regimes outside n.º 3.5; otherwise `(conservatória, RNPC)`. -/
def feeSplit (r : ImmediateRegime) (publicationFee : Cents) : Option (Cents × Cents) :=
  match r with
  | .companyImmediate | .associationImmediate | .cooperativeImmediate =>
    let net := regimeFee r - (if regimeIncludesPublication r then publicationFee else 0)
    let rnpc := net / 3
    some (net - rnpc, rnpc)
  | _ => none

/-- Kinds of hierarchical appeal (art. 27 n.º 5). -/
inductive AppealKind where
  | other | accountOrCertificateRefusal
  deriving DecidableEq, Repr

/-- Outcome of the appeal. -/
inductive AppealOutcome where
  | dismissed | upheld | partiallyUpheld
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 5.1 e 5.1.1 (vigor 2024-04-04). Fee per hierarchical appeal: 175 euros;
120 euros for an appeal against a "conta" or a refusal to issue a certidão (read as replacing the general fee). -/
def appealFee : AppealKind → Cents
  | .other => 17500
  | .accountOrCertificateRefusal => 12000

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 5.2 e 5.3 (vigor 2024-04-04). Refund: full if the appeal succeeds; if
partially upheld the n.º 5.1 fee is halved and the n.º 5.1.1 fee refunded in full; nothing if dismissed. -/
def appealRefund (k : AppealKind) : AppealOutcome → Cents
  | .dismissed => 0
  | .upheld => appealFee k
  | .partiallyUpheld =>
    match k with
    | .other => appealFee k / 2
    | .accountOrCertificateRefusal => appealFee k

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 5.1 a 5.3 (vigor 2024-04-04). What the appellant finally pays. -/
def appealNetPaid (k : AppealKind) (o : AppealOutcome) : Cents := appealFee k - appealRefund k o

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 5.1, 5.1.1 e 5.3 (vigor 2024-04-04). Alternative (cumulative) reading in
which an appeal against a conta pays both the n.º 5.1 and the n.º 5.1.1 fees; n.º 5.3 then halves the first and refunds
the second. -/
def appealNetPaidCumulative (k : AppealKind) (o : AppealOutcome) : Cents :=
  match k, o with
  | .other, .dismissed => 17500
  | .other, .upheld => 0
  | .other, .partiallyUpheld => 17500 / 2
  | .accountOrCertificateRefusal, .dismissed => 17500 + 12000
  | .accountOrCertificateRefusal, .upheld => 0
  | .accountOrCertificateRefusal, .partiallyUpheld => 17500 / 2

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 5.4 (vigor 2024-04-04). Refund of the n.º 5.1.1 fee when the account is
rectified ex officio on the grounds of the appeal, the appeal having ended for lack of its prerequisites. -/
def officiousRectificationRefund (rectifiedOnAppealGrounds appealEndedForLackOfPrerequisites : Bool) : Cents :=
  if rectifiedOnAppealGrounds && appealEndedForLackOfPrerequisites then 12000 else 0

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 6 (vigor 2024-04-04). 50 euros per certificate issued under art. 133 RSRN. -/
def certificateFee (n : Nat) : Cents := 5000 * (n : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 7.1 e 7.2 (vigor 2024-04-04). Recognition of a signature (or letter and
signature): 12 euros; 16,50 euros if, at the request of the parties, it mentions a special circumstance. -/
def recognitionFee (specialCircumstanceMention : Bool) : Cents :=
  if specialCircumstanceMention then 1650 else 1200

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 7.3 e 7.4 (vigor 2024-04-04). Authentication term of a document outside
n.º 7.7: 24 euros with one party, plus 6,50 euros for each further party. -/
def authenticationFee (parties : Nat) : Cents := 2400 + 650 * ((parties - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 7.5 e 7.6 (vigor 2024-04-04). Authentication term of a power of attorney:
20 euros with one mandante and one mandatário, plus 10 euros for each additional mandante or mandatário. -/
def proxyAuthenticationFee (mandantes mandatarios : Nat) : Cents :=
  2000 + 1000 * (((mandantes - 1) + (mandatarios - 1) : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 7.7, 7.7.1, 7.7.2 e 7.7.3 (vigor 2024-04-04). Authentication term of a
private document titling acts subject to land registration (art. 24 DL 116/2008): 175 euros, plus 10 euros per party
beyond the first, 50 euros per act beyond the first and 25 euros per property beyond the first. -/
def propertyAuthenticationFee (parties acts properties : Nat) : Cents :=
  17500 + 1000 * ((parties - 1 : Nat) : Int) + 5000 * ((acts - 1 : Nat) : Int) + 2500 * ((properties - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 7.3 a 7.7 (vigor 2024-04-04). Authentication fee of an ordinary document:
n.º 7.7 applies to documents titling acts subject to registration under art. 24 DL 116/2008, n.º 7.3/7.4 otherwise. -/
def documentAuthenticationFee (titlesActSubjectToLandRegistration : Bool) (parties acts properties : Nat) : Cents :=
  if titlesActSubjectToLandRegistration then propertyAuthenticationFee parties acts properties
  else authenticationFee parties

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 8.1 e 8.2 (vigor 2024-04-04). Certificate of exactness of a sworn
translation: 25 euros per document; translation of documents: 20 euros per page. -/
def translationFee (documentsCertified pagesTranslated : Nat) : Cents :=
  2500 * (documentsCertified : Int) + 2000 * (pagesTranslated : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 9.1 e 9.2 (vigor 2024-04-04). Pública-forma, conferência or photocopy
with conferência: 18 euros up to four pages, plus 1 euro per page from the fifth, the surcharge capped at 150 euros. -/
def copyFee (pages : Nat) : Cents :=
  1800 + cmin (100 * ((pages - 4 : Nat) : Int)) 15000

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 9.1 e 9.2 (vigor 2024-04-04). Alternative reading: the limit of 150 euros
caps the whole fee, not only the surcharge. -/
def copyFeeTotalCap (pages : Nat) : Cents :=
  cmin (1800 + 100 * ((pages - 4 : Nat) : Int)) 15000

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 9.3 (vigor 2024-04-04). 17 euros per certification of the conformity of an
electronic document with the original, with its digitisation. -/
def electronicConformityFee (n : Nat) : Cents := 1700 * (n : Int)

/-- Source: DL 322-A/2001 [anexo] art. 27 n.º 10.1 e 10.2 (vigor 2024-04-04). Special registry operations (SIR): asking
the parties for documents obtainable only outside the registry databases costs the "suprimento de deficiências" fee;
identifying the assets by consulting the databases at the parties' request costs the uncertified photocopy fees. Both
fees are inputs (other articles). -/
def specialOperationExtras (documentsRequested identificationByConsultation : Bool)
    (deficiencyFee photocopyFee : Cents) : Cents :=
  (if documentsRequested then deficiencyFee else 0) + (if identificationByConsultation then photocopyFee else 0)

/-- Monotone in the number of sheets: more sheets never cost less. -/
theorem faxEmolument_mono (d : FaxDestination) (s : Nat) : faxEmolument d s ≤ faxEmolument d (s + 1) := by
  cases d <;> simp [faxEmolument, faxExtraSheet] <;> omega

/-- Up to seven sheets the price is the base price. -/
theorem faxEmolument_flat (d : FaxDestination) (s : Nat) (h : s ≤ 7) : faxEmolument d s = faxBase d := by
  have : s - 7 = 0 := by omega
  simp [faxEmolument, this]

/-- The split of n.º 3.5 hands out exactly the fee minus the publication fee deducted. -/
theorem feeSplit_sum (r : ImmediateRegime) (pub : Cents) (a b : Cents) (h : feeSplit r pub = some (a, b)) :
    a + b = regimeFee r - (if regimeIncludesPublication r then pub else 0) := by
  cases r <;> simp [feeSplit] at h <;> omega

/-- For companies with publication fee 100 euros the conservatória gets two thirds of 260 euros (rounded) and RNPC the rest. -/
theorem feeSplit_company_example :
    feeSplit .companyImmediate 10000 = some (17334, 8666) := by decide

/-- Reading difference for n.º 5.3: for an appeal against a conta that is partially upheld, the replacement reading
leaves nothing to pay, the cumulative reading leaves 87,50 euros. -/
theorem appeal_readings_differ :
    appealNetPaid .accountOrCertificateRefusal .partiallyUpheld = 0 ∧
    appealNetPaidCumulative .accountOrCertificateRefusal .partiallyUpheld = 8750 := by decide

/-- The two readings agree for other appeals. -/
theorem appeal_readings_agree_other (o : AppealOutcome) :
    appealNetPaid .other o = appealNetPaidCumulative .other o := by
  cases o <;> decide

/-- The refund never exceeds the fee paid. -/
theorem appealRefund_le (k : AppealKind) (o : AppealOutcome) : appealRefund k o ≤ appealFee k := by
  cases k <;> cases o <;> decide

/-- The two readings of the 150-euro limit of n.º 9.2 agree up to 136 pages and differ from page 137 on. -/
theorem copyFee_readings_agree (p : Nat) (h : p ≤ 136) : copyFee p = copyFeeTotalCap p := by
  unfold copyFee copyFeeTotalCap cmin
  repeat' split
  all_goals omega

theorem copyFee_readings_differ : copyFee 200 = 16800 ∧ copyFeeTotalCap 200 = 15000 := by decide

/-- Copy fee is monotone in the number of pages. -/
theorem copyFee_mono (p : Nat) : copyFee p ≤ copyFee (p + 1) := by
  unfold copyFee cmin
  repeat' split
  all_goals omega

/-! ## Art. 27-A — Procedimento especial de transmissão, oneração e registo de imóveis -/

/-- Data of a special procedure (art. 27-A). -/
structure SpecialProcedure where
  factsRegistered : Nat
  isExchange : Bool
  exchangeWithMortgage : Bool
  properties : Nat
  constitutesHorizontalProperty : Bool
  subordinateDescriptions : Nat
  modifiesHorizontalTitle : Bool
  descriptionsCreatedOrAltered : Nat
  mereReproductionsOrReferences : Nat

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 1, 1.1 e 2 (vigor 2015-11-01). Basic fee: 375 euros if only one fact is
registered (n.º 2); otherwise 700 euros regardless of the number of registry acts (n.º 1), plus 225 euros when the
procedure titles an exchange with one or more mortgages (n.º 1.1). -/
def baseFee (p : SpecialProcedure) : Cents :=
  if p.factsRegistered = 1 then 37500
  else 70000 + (if p.isExchange && p.exchangeWithMortgage then 22500 else 0)

/-- Cap of 30 000 euros on the surcharges of n.os 3, 3.1 and 7. -/
def surchargeCap : Cents := 3000000

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 3, 3.1 e 3.2 (vigor 2015-11-01). 25 euros per subordinate description
when horizontal property is constituted, and 25 euros per description created or altered when the constitutive title is
modified (mere reproductions of entries and references to "cotas" excluded), each capped at 30 000 euros. -/
def horizontalSurcharge (p : SpecialProcedure) : Cents :=
  (if p.constitutesHorizontalProperty then cmin (2500 * (p.subordinateDescriptions : Int)) surchargeCap else 0) +
  (if p.modifiesHorizontalTitle then
    cmin (2500 * ((p.descriptionsCreatedOrAltered - p.mereReproductionsOrReferences : Nat) : Int)) surchargeCap
  else 0)

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 7 e 7.1 (vigor 2015-11-01). 50 euros per property beyond the first
(beyond the second in an exchange), capped at 30 000 euros. -/
def extraPropertySurcharge (p : SpecialProcedure) : Cents :=
  cmin (5000 * ((if p.isExchange then p.properties - 2 else p.properties - 1 : Nat) : Int)) surchargeCap

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 1 a 3.2, 7, 7.1 e 10 (vigor 2015-11-01). Single value of a completed
procedure: base fee plus horizontal-property surcharges plus extra-property surcharge. -/
def procedureFee (p : SpecialProcedure) : Cents :=
  baseFee p + horizontalSurcharge p + extraPropertySurcharge p

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 4 (vigor 2015-11-01). If the procedure is abandoned or not concluded for
reasons attributable to the parties, one third of the emolument is due (rounded down). -/
def abandonedFee (p : SpecialProcedure) : Cents := procedureFee p / 3

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 5 e 5.1 (vigor 2015-11-01). Each consultation of registry databases costs
the lowest price of a certidão for that kind of registry (online if it exists, paper otherwise), but only if there is no
valid access code to a permanent certidão and the parties did not present the paper certidão. -/
def consultationFee (hasValidPermanentCertificateCode paperCertificatePresented : Bool)
    (prices : List (Option Cents × Cents)) : Cents :=
  if hasValidPermanentCertificateCode || paperCertificatePresented then 0
  else (prices.map fun (online, paper) => match online with | some o => o | none => paper).sum

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 6 (vigor 2015-11-01). 50 euros for a certificate on a procedure not
concluded for reasons attributable to the parties. -/
def unfinishedCertificateFee : Cents := 5000

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 8 (vigor 2015-11-01). 50 euros for a rectification document drawn up in
the procedure for an error not attributable to the services. -/
def rectificationDocumentFee (errorAttributableToServices : Bool) : Cents :=
  if errorAttributableToServices then 0 else 5000

/-- Source: DL 322-A/2001 [anexo] art. 27-A n.º 9 (vigor 2015-11-01). 50 euros per annotation to the document titling the
legal transaction, including rectifications not attributable to the services. -/
def annotationFee (annotations : Nat) : Cents := 5000 * (annotations : Int)

/-- A single registered fact costs 375 euros, any other number of facts at least 700 euros: a cliff of 325 euros when
the second fact is registered. -/
theorem baseFee_cliff (p : SpecialProcedure) (q : SpecialProcedure) (h1 : p.factsRegistered = 1) (h2 : q.factsRegistered ≠ 1) :
    baseFee p + 32500 ≤ baseFee q := by
  unfold baseFee; simp [h1, h2]; split <;> omega

/-- The exchange-with-mortgage surcharge of n.º 1.1 never applies to a one-fact procedure (n.º 2). -/
theorem exchange_surcharge_not_in_single_fact (p : SpecialProcedure) (h : p.factsRegistered = 1) :
    baseFee p = 37500 := by
  simp [baseFee, h]

/-- Each surcharge is capped at 30 000 euros, so the single value is bounded. -/
theorem procedureFee_le (p : SpecialProcedure) : procedureFee p ≤ 70000 + 22500 + 2 * 3000000 + 3000000 := by
  unfold procedureFee baseFee horizontalSurcharge extraPropertySurcharge surchargeCap cmin
  repeat' split
  all_goals omega

/-- The fee of an abandoned procedure never exceeds that of the completed one. -/
theorem abandonedFee_le (p : SpecialProcedure) (h : 0 ≤ procedureFee p) : abandonedFee p ≤ procedureFee p := by
  unfold abandonedFee; omega

/-! ## Art. 27-C — Emolumentos do registo de fundações -/

/-- Kinds of foundation registry act. -/
inductive FoundationAct where
  | recognition | openForeignRepresentation | other
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 27-C n.º 1, 2 e 3 (vigor 2020-01-01). 300 euros for recognition, 180 euros for the
opening of a permanent representation of a foreign foundation, 150 euros for any other registry act. -/
def foundationFee : FoundationAct → Cents
  | .recognition => 30000
  | .openForeignRepresentation => 18000
  | .other => 15000

/-- Source: DL 322-A/2001 [anexo] art. 27-C n.º 8 (vigor 2020-01-01). An inscription with several facts costs the highest
fee plus 50 % of the fee of each other fact. -/
def multiFactFee (facts : List FoundationAct) : Cents :=
  let fees := facts.map foundationFee
  let mx := fees.foldl cmax 0
  mx + (fees.sum - mx) / 2

/-- Source: DL 322-A/2001 [anexo] art. 27-C n.º 1 a 4, 8, 9 e 11 (vigor 2020-01-01). Fee of one registration: n.º 8 fee,
doubled when urgent (n.º 4), nothing when it is based on an official communication of the Secretaria-Geral da
Presidência do Conselho de Ministros in the cases of n.º 11. -/
def foundationRegistrationFee (facts : List FoundationAct) (urgent coveredByOfficialCommunication : Bool) : Cents :=
  if coveredByOfficialCommunication then 0
  else multiFactFee facts + (if urgent then multiFactFee facts else 0)

/-- Source: DL 322-A/2001 [anexo] art. 27-C n.º 5, 6 e 7 (vigor 2020-01-01). Ex officio supply of deficiencies: 30 euros;
withdrawal of the request: 20 euros; refusal of registration: 50 euros. -/
def foundationAncillaryFee : Nat → Cents
  | 0 => 3000
  | 1 => 2000
  | _ => 5000

/-- Source: DL 322-A/2001 [anexo] art. 27-C n.º 10 (vigor 2020-01-01). The other registry fees of the Regulamento apply to
foundations to the extent the act is analogous (the amount is the input `analogousFee`). -/
def foundationAnalogousFee (analogousActExists : Bool) (analogousFee : Cents) : Cents :=
  if analogousActExists then analogousFee else 0

/-- With a single fact the fee is that of the act. -/
theorem multiFactFee_single (a : FoundationAct) : multiFactFee [a] = foundationFee a := by
  cases a <;> decide

/-- With two facts the fee is at least the highest and at most the sum of the two fees. -/
theorem multiFactFee_pair (a b : FoundationAct) :
    cmax (foundationFee a) (foundationFee b) ≤ multiFactFee [a, b] ∧
    multiFactFee [a, b] ≤ foundationFee a + foundationFee b := by
  cases a <;> cases b <;> decide

/-- All the fees of n.os 1 to 3 are even, so the "50 %" of n.º 8 is exact. -/
theorem foundationFee_even (a : FoundationAct) : foundationFee a % 2 = 0 := by
  cases a <;> decide

/-- Urgency doubles the fee. -/
theorem urgent_doubles (facts : List FoundationAct) :
    foundationRegistrationFee facts true false = 2 * foundationRegistrationFee facts false false := by
  simp [foundationRegistrationFee]; omega

/-! ## Art. 28 — Isenções ou reduções emolumentares -/

/-- Kind of deed. -/
inductive DeedKind where
  | saleAndPurchase | gift | partitionMortisCausa | other
  deriving DecidableEq, Repr

/-- Nature of the property. -/
inductive PropertyNature where
  | rustic | urban
  deriving DecidableEq, Repr

/-- Facts about a deed for art. 28 n.os 1 to 8. -/
structure Deed where
  kind : DeedKind
  nature : PropertyNature
  ownPermanentHome : Bool
  isolatedUndividedShare : Bool
  acquirerEndsWithWholeOwnership : Bool
  ownershipAndUsufructTogetherSameSubject : Bool

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 1.1 a 1.6 (vigor 2026-04-16). Reduction of the deed fee by act value, in
24ths: up to 5000 euros 18/24 (three quarters); to 10000 16/24 (two thirds); to 15000 12/24 (one half); to 25000 8/24
(one third); to 35000 6/24 (one quarter); to 80000 3/24 (one eighth); above 80000 euros none. -/
def deedReduction24 (value : Cents) : Nat :=
  if value ≤ 500000 then 18
  else if value ≤ 1000000 then 16
  else if value ≤ 1500000 then 12
  else if value ≤ 2500000 then 8
  else if value ≤ 3500000 then 6
  else if value ≤ 8000000 then 3
  else 0

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 1, 4, 6 e 7 (vigor 2026-04-16). Whether the table of n.º 1 applies to a
deed: sale, gift or partition mortis causa of rustic property (n.º 1); purchase for own permanent home (n.º 4), where an
isolated undivided share of urban property needs the buyer to end up with the whole ownership (n.º 6); or simultaneous
acquisition of ownership and usufruct of urban property for own permanent home by the same subject (n.º 7). -/
def deedBenefitApplies (d : Deed) : Bool :=
  let listedKind := d.kind != .other
  let n1 := d.nature == .rustic && listedKind
  let n4n6 := d.kind == .saleAndPurchase && d.ownPermanentHome &&
    (d.nature == .rustic || !d.isolatedUndividedShare || d.acquirerEndsWithWholeOwnership)
  let n7 := d.nature == .urban && d.kind == .saleAndPurchase && d.ownPermanentHome &&
    d.ownershipAndUsufructTogetherSameSubject
  n1 || n4n6 || n7

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 8 (vigor 2026-04-16). Value of the act for n.º 1: the global price or total
value attributed to the properties, or the sum of their patrimonial values if higher. -/
def actValue (priceOrAttributedValue patrimonialSum : Cents) : Cents := cmax priceOrAttributedValue patrimonialSum

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 1 e 5 (vigor 2026-04-16). Reduction in 24ths actually applied to the deed fee:
that of the table, or, for acquisitions under the conta poupança-habitação regime, the larger of the table and that
regime's own reduction (`cphReduction24`). -/
def appliedReduction24 (d : Deed) (value : Cents) (cphReduction24 : Option Nat) : Nat :=
  if deedBenefitApplies d then
    match cphReduction24 with
    | some c => if deedReduction24 value ≤ c then c else deedReduction24 value
    | none => deedReduction24 value
  else 0

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 1 (vigor 2026-04-16). Deed fee after the reduction (reduction rounded down). -/
def reducedDeedFee (fee : Cents) (d : Deed) (value : Cents) (cphReduction24 : Option Nat) : Cents :=
  fee - fee * (appliedReduction24 d value cphReduction24 : Int) / 24

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 2 e 3 (vigor 2026-04-16). Certidões to instruct the gift and partition deeds
of n.º 1 (rustic property) get half off; the certidão must state its purpose, the only one it may be used for. -/
def certificateReduction (fee : Cents) (kind : DeedKind) (nature : PropertyNature) : Cents :=
  if (kind == .gift || kind == .partitionMortisCausa) && nature == .rustic then fee - fee / 2 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 3 (vigor 2026-04-16). A certidão with the reduction must mention its purpose. -/
def reducedCertificateValid (mentionsPurpose : Bool) : Prop := mentionsPurpose = true

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 9 (vigor 2026-04-16). Acts under a legal urgency regime, and those that must
be drawn up beforehand because of a dependency, do not pay the urgency fee. -/
def urgencyFeeDue (urgencyFee : Cents) (underLegalUrgencyRegime requiredBeforeSuchAct : Bool) : Cents :=
  if underLegalUrgencyRegime || requiredBeforeSuchAct then 0 else urgencyFee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 10.1, 10.2 e 10.3 (vigor 2026-04-16). Reduction (num, den) for the fees of
partial copies of the car registry requested by a municipality for Código da Estrada enforcement, by voters:
up to 10 000 one half, more than 10 000 and fewer than 50 000 one third, more than 50 000 and fewer than 100 000 one quarter. -/
def municipalReduction (voters : Nat) : Option (Nat × Nat) :=
  if voters ≤ 10000 then some (1, 2)
  else if 10000 < voters ∧ voters < 50000 then some (1, 3)
  else if 50000 < voters ∧ voters < 100000 then some (1, 4)
  else none

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 10 (vigor 2026-04-16). Fee after the municipal reduction, if the request is
made and carried out by the municipality in its exclusive Código da Estrada competences. -/
def municipalFee (fee : Cents) (voters : Nat) (exclusiveRoadCodeCompetence : Bool) : Cents :=
  match municipalReduction voters with
  | some (n, d) => if exclusiveRoadCodeCompetence then fee - fee * (n : Int) / (d : Int) else fee
  | none => fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 18 (vigor 2026-04-16). Notarial and registry acts required to carry out
measures of an insolvency plan judicially approved, aimed at rehabilitating the company, are exempt. -/
def insolvencyPlanFee (fee : Cents) (requiredForApprovedRecoveryPlan : Bool) : Cents :=
  if requiredForApprovedRecoveryPlan then 0 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 21 (vigor 2026-04-16). The fee of the immediate constitution of a student
association (art. 27 n.º 3.2: 300 euros) is reduced by 100 euros. -/
def studentAssociationFee : Cents := regimeFee .associationImmediate - 10000

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 25 (vigor 2026-04-16). Registry acts of arts. 22 and 25 requested
electronically: all component fees reduced by 15 %. -/
def electronicReduction25 (fee : Cents) (electronic : Bool) : Cents :=
  if electronic then fee - fee * 15 / 100 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 26 (vigor 2026-04-16). Land registry acts of art. 21 n.os 2.1 and 2.12
requested electronically: reduced by 10 % when no provisional registration is requested or required under art. 92 n.º 1
g) to j) of the Código do Registo Predial. -/
def electronicReduction26 (fee : Cents) (electronic provisionalRequestedOrRequired : Bool) : Cents :=
  if electronic && !provisionalRequestedOrRequired then fee - fee * 10 / 100 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 27 (vigor 2026-04-16). Land registry acts of art. 21 n.os 2.7, 2.16.2, 2.17
and 3 requested electronically: reduced by 10 %. -/
def electronicReduction27 (fee : Cents) (electronic : Bool) : Cents :=
  if electronic then fee - fee * 10 / 100 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 28 (vigor 2026-04-16). A deposit registration promoted by the conservatória
under art. 29-A of the Código do Registo Comercial does not pay the art. 22 n.º 3 fee. -/
def depositRegistrationFee (fee : Cents) (promotedByConservatoria : Bool) : Cents :=
  if promotedByConservatoria then 0 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 31 (vigor 2026-04-16). Certidões, probative documents, recognitions of
signatures and other acts for electoral purposes are exempt. -/
def electoralPurposeFee (fee : Cents) (forElectoralPurposes : Bool) : Cents :=
  if forElectoralPurposes then 0 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 32 (vigor 2026-04-16). Online access by the entities responsible for the
vehicle-registration electronic device databases: the amount of art. 25 n.º 5.3.2.5 has a monthly cap set by order of the
Minister of Justice (input). -/
def onlineAccessMonthlyFee (amount monthlyCap : Cents) : Cents := cmin amount monthlyCap

/-- A property for the reductions of n.º 33. -/
structure Parcel where
  rustic : Bool
  patrimonialValue : Cents
  declaredValue : Cents
  attributedValue : Cents

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 33.2 (vigor 2026-04-16). Value of a property for n.º 33: its patrimonial value,
the declared value or the value the parties attribute, whichever is higher. -/
def parcelValue (p : Parcel) : Cents := cmax p.patrimonialValue (cmax p.declaredValue p.attributedValue)

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 33, 33.1 e 33.1.1 (vigor 2026-04-16). The act concerns only rustic properties
each worth less than 10 000 euros (and there is at least one property). -/
def onlySmallRustic (ps : List Parcel) : Bool :=
  !ps.isEmpty && ps.all fun p => p.rustic && parcelValue p < 1000000

/-- Provisions reduced by n.º 33. -/
inductive SmallRusticProvision where
  | art21AndArt27n77   -- n.º 33: 65 %
  | art27A             -- n.º 33.1: 50 %
  | art18              -- n.º 33.1.1: 50 %
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 33, 33.1 e 33.1.1 (vigor 2026-04-16). Percentage reduction: 65 % for the
listed fees of art. 21 and art. 27 n.º 7.7 to 7.7.3, 50 % for the procedure of art. 27-A n.os 1 and 2 and for art. 18
n.os 6.2 to 6.10.5.1. -/
def smallRusticPercent : SmallRusticProvision → Int
  | .art21AndArt27n77 => 65
  | .art27A => 50
  | .art18 => 50

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 33 a 33.2 (vigor 2026-04-16). Fee after the small-rustic reduction. -/
def smallRusticFee (fee : Cents) (prov : SmallRusticProvision) (ps : List Parcel) : Cents :=
  if onlySmallRustic ps then fee - fee * smallRusticPercent prov / 100 else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 34 (vigor 2026-04-16). Registry acts on a rustic or mixed property made
available in the land exchange or land bank, related to that purpose: reduced by 75 %. -/
def landBankFee (fee : Cents) (ruralOrMixed availableInLandBank relatedToThatPurpose : Bool) : Cents :=
  if ruralOrMixed && availableInLandBank && relatedToThatPurpose then fee - fee * 75 / 100 else fee

/-- Add `k` months to a date, clamping the day to the length of the resulting month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Go back `k` years, clamping 29 February. -/
def subYears (t : Date) (k : Nat) : Date :=
  ⟨t.y - k, t.m, min t.d (Date.daysInMonth (t.y - k) t.m)⟩

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 35 e 36 (vigor 2026-04-16). Registry acts on rustic properties for forest
exploitation acquired by a recognised EGF (or UGF) or its associates, who within six months of the acquisition place the
properties under that entity's management: reduced by 75 %. -/
def forestManagementFee (fee : Cents) (acquiredForForestExploitation acquirerIsRecognisedEntityOrAssociate : Bool)
    (acquisition : Date) (placedUnderManagement : Option Date) : Cents :=
  match placedUnderManagement with
  | some d =>
    if acquiredForForestExploitation && acquirerIsRecognisedEntityOrAssociate && d ≤ addMonths acquisition 6 then
      fee - fee * 75 / 100
    else fee
  | none => fee

/-- An acquirer for n.os 37 to 41. -/
structure Acquirer where
  birth : Date
  dependentForIrsInYear : Bool
  /-- Urban housing property holdings: (start, end), `none` end = still held. -/
  housingHoldings : List (Date × Option Date)
  /-- Weight for proportional reduction (n.º 39). -/
  weight : Nat

/-- Completed years on a date. -/
def ageOn (birth today : Date) : Nat :=
  today.y - birth.y - (if today.m < birth.m ∨ (today.m = birth.m ∧ today.d < birth.d) then 1 else 0)

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 38 (vigor 2026-04-16). Holds (or held in the three years before the
transmission) ownership or a parcel right over an urban property for housing: some holding interval meets
[transfer date minus three years, transfer date]. -/
def holdsHousingProperty (a : Acquirer) (transfer : Date) : Bool :=
  a.housingHoldings.any fun (s, e) =>
    s ≤ transfer && (match e with | none => true | some e => subYears transfer 3 ≤ e)

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 37 a) e 38 (vigor 2026-04-16). The acquirer fulfils the personal conditions:
at most 35 years old at the transmission, not a dependent for IRS (art. 13 CIRS) that year, and not excluded by n.º 38. -/
def acquirerQualifies (a : Acquirer) (transfer : Date) : Bool :=
  ageOn a.birth transfer ≤ 35 && !a.dependentForIrsInYear && !holdsHousingProperty a transfer

/-- The property for n.º 37. -/
structure FirstHomeProperty where
  urban : Bool
  exclusivelyOwnPermanentHome : Bool
  firstOnerousAcquisition : Bool
  taxableValue : Cents
  /-- Upper limit of the 4th bracket of art. 17 n.º 1 a) CIMT (not in the text). -/
  fourthBracketLimit : Cents
  transfer : Date

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 37 a) (vigor 2026-04-16). The property side of the exemption of the
acquisition registry: first onerous acquisition of an urban property exclusively for own permanent home, with taxable
value (art. 12 n.º 1 CIMT) not above the 4th bracket limit. -/
def propertyQualifies (p : FirstHomeProperty) : Bool :=
  p.urban && p.exclusivelyOwnPermanentHome && p.firstOnerousAcquisition && p.taxableValue ≤ p.fourthBracketLimit

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 37 a) e b), 38 e 39 (vigor 2026-04-16). Fee of the acquisition registry
(`acquisitionFee`) or of the voluntary mortgage guaranteeing the loan for that acquisition (`mortgageFee`), after the
exemptions: nothing if all acquirers qualify, proportional reduction by weight if only some do, and the full fee if none. -/
def firstHomeRegistryFee (fee : Cents) (p : FirstHomeProperty) (as : List Acquirer) : Cents :=
  let total := (as.map (·.weight)).sum
  let ok := ((as.filter fun a => acquirerQualifies a p.transfer).map (·.weight)).sum
  if propertyQualifies p && 0 < total then fee - fee * (ok : Int) / (total : Int) else fee

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 40 e 41 (vigor 2026-04-16). Reduction of the fee of the special procedure
of art. 27-A n.os 1 and 2 when used for the n.º 37 a) situation: 225 euros (one fact) or 450 euros (more than one) when all
acquirers qualify, and half of those amounts (112,50 / 225 euros) when only some of them do. -/
def procedureReduction (propertyOk : Bool) (qualifying total : Nat) (oneFact : Bool) : Cents :=
  if !propertyOk || qualifying = 0 || total = 0 then 0
  else if qualifying = total then (if oneFact then 22500 else 45000)
  else (if oneFact then 11250 else 22500)

/-- Source: DL 322-A/2001 [anexo] art. 28 n.º 40 e 41 (vigor 2026-04-16). Fee of the art. 27-A procedure after the reduction. -/
def firstHomeProcedureFee (p : SpecialProcedure) (prop : FirstHomeProperty) (as : List Acquirer) : Cents :=
  procedureFee p - procedureReduction (propertyQualifies prop)
    (as.filter fun a => acquirerQualifies a prop.transfer).length as.length (p.factsRegistered = 1)

/-- The table of n.º 1 is non-increasing in the value of the act. -/
theorem deedReduction_antitone (v w : Cents) (h : v ≤ w) : deedReduction24 w ≤ deedReduction24 v := by
  unfold deedReduction24
  repeat' split
  all_goals omega

/-- Cliff at 80 000 euros: at exactly 80 000 euros three 24ths are deducted, one cent more and nothing. -/
theorem deedReduction_cliff : deedReduction24 8000000 = 3 ∧ deedReduction24 8000001 = 0 := by decide

theorem deedReduction24_le (v : Cents) : deedReduction24 v ≤ 18 := by
  unfold deedReduction24
  repeat' split
  all_goals omega

/-- Reduction never exceeds the fee: the reduced fee lies between zero and the fee. -/
theorem reducedDeedFee_bounds (fee : Cents) (h : 0 ≤ fee) (d : Deed) (v : Cents) :
    0 ≤ reducedDeedFee fee d v none ∧ reducedDeedFee fee d v none ≤ fee := by
  have hr : appliedReduction24 d v none ≤ 18 := by
    have := deedReduction24_le v
    unfold appliedReduction24
    split
    · simpa using this
    · omega
  unfold reducedDeedFee
  generalize appliedReduction24 d v none = r at hr
  have h1 : fee * (r : Int) ≤ fee * 18 := Int.mul_le_mul_of_nonneg_left (by omega) h
  have h2 : 0 ≤ fee * (r : Int) := Int.mul_nonneg h (by omega)
  omega

/-- The conta poupança-habitação rule can only increase the reduction (n.º 5: applies "se for mais favorável"). -/
theorem cph_never_hurts (d : Deed) (v : Cents) (c : Nat) :
    appliedReduction24 d v none ≤ appliedReduction24 d v (some c) := by
  unfold appliedReduction24
  split
  · simp only []
    repeat' split
    all_goals omega
  · omega

/-- An isolated undivided share of an urban property for own home does not get the benefit unless the buyer ends with
the whole ownership (n.º 6), absent the n.º 7 route. -/
theorem undivided_share_needs_concentration :
    deedBenefitApplies ⟨.saleAndPurchase, .urban, true, true, false, false⟩ = false := by decide

/-- Finding: municipalities with exactly 50 000 voters fall in none of n.os 10.1 to 10.3 (literal reading). -/
theorem municipal_gap_at_50000 :
    municipalReduction 50000 = none ∧ municipalReduction 49999 = some (1, 3) ∧
    municipalReduction 50001 = some (1, 4) := by decide

/-- Within the covered range the reduction is the larger the smaller the municipality (outside the gap). -/
theorem municipal_reduction_monotone :
    municipalReduction 10000 = some (1, 2) ∧ municipalReduction 10001 = some (1, 3) ∧
    municipalReduction 99999 = some (1, 4) ∧ municipalReduction 100000 = none := by decide

/-- The 65 % reduction of n.º 33 is deeper than the 50 % ones. -/
theorem smallRustic_percent_order :
    smallRusticPercent .art27A < smallRusticPercent .art21AndArt27n77 := by decide

/-- A property of exactly 10 000 euros does not qualify for the small-rustic reductions (strictly below). -/
theorem small_rustic_threshold :
    onlySmallRustic [⟨true, 999999, 0, 0⟩] = true ∧ onlySmallRustic [⟨true, 1000000, 0, 0⟩] = false ∧
    onlySmallRustic [] = false := by decide

/-- The n.º 41 reductions are exactly half of the n.º 40 ones. -/
theorem partial_reduction_is_half (oneFact : Bool) :
    2 * procedureReduction true 1 2 oneFact = procedureReduction true 2 2 oneFact := by
  cases oneFact <;> decide

/-- The n.º 40 reduction never exceeds the fee of the procedure it reduces (375 or 700 euros base). -/
theorem procedure_reduction_le_base (p : SpecialProcedure) (ok : Bool) (q t : Nat) :
    procedureReduction ok q t (p.factsRegistered = 1) ≤ baseFee p := by
  unfold procedureReduction baseFee
  by_cases h : p.factsRegistered = 1
  · simp only [h, decide_true, if_true]
    repeat' split
    all_goals omega
  · simp only [h, decide_false, if_false]
    repeat' split
    all_goals omega

/-- The family-home exemption gives no relief when no acquirer qualifies. -/
theorem no_qualifying_acquirer (fee : Cents) (p : FirstHomeProperty) : firstHomeRegistryFee fee p [] = fee := by
  simp [firstHomeRegistryFee]

/-- An acquirer who held an urban dwelling within the three years before the transfer is excluded (n.º 38). -/
theorem holder_excluded :
    acquirerQualifies ⟨⟨1995, 5, 5⟩, false, [(⟨2019, 1, 1⟩, some ⟨2021, 6, 1⟩)], 1⟩ ⟨2023, 3, 1⟩ = false ∧
    acquirerQualifies ⟨⟨1995, 5, 5⟩, false, [(⟨2019, 1, 1⟩, some ⟨2019, 6, 1⟩)], 1⟩ ⟨2023, 3, 1⟩ = true := by decide

/-- Age limit: 35 years and some days still qualifies, 36th birthday on the transfer date does not. -/
theorem age_limit :
    acquirerQualifies ⟨⟨1988, 3, 2⟩, false, [], 1⟩ ⟨2023, 3, 1⟩ = true ∧
    acquirerQualifies ⟨⟨1987, 3, 1⟩, false, [], 1⟩ ⟨2023, 3, 1⟩ = false := by decide

end Law.Acts.DL_322_A_2001.P002
