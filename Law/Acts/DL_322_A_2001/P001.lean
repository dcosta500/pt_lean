import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 322-A/2001 (Regulamento Emolumentar dos Registos e Notariado, anexo) — batch 001

## Articles formalized
4 (validity of emolumentary exemptions), 18 (registo civil e nacionalidade), 20 (notariado),
21 (registo predial), 22 (registo comercial), 23 (RNPC), 24 (registo de navios) and 25 (registo de
automóveis). Batch 002 (`P002.lean`) has arts. 27, 27-A, 27-C and 28; nothing is imported from it.

## Modelling choices and readings
* Money is integer cents (`Law.Cents`, spelled `Int` in signatures so that `omega` reads
  literals): `e 175` is 175 euros, `0,10` euros is `10`. Each article is in its own sub-namespace
  (`Art18`, `Art20`, ...). A "verba" is a constructor of an inductive type plus a fee function.
* Art. 5 of the Regulamento rules on doubts. N.º 1: "As disposições tabelares não admitem
  interpretação extensiva nem integração analógica." N.º 2: "Em caso de dúvida sobre o emolumento
  devido, cobrar-se-á sempre o menor."
* Certificates and copies of documents (art. 18 n.º 7.1.1.1.1, art. 22 n.º 13.5.1): the limit of
  150 euros caps the whole fee, the lower reading (art. 5 n.º 2). The other, a cap on what the
  extra pages add, is `documentCertificateFeeSurchargeCap` (`docFee_readings_differ`).
* The other limits are caps on the surcharge (the other reading caps the whole fee), because the
  text ties them to it: "acrescido de ... por cada prédio/navio a mais, até ao limite de", "a ele
  acresce por cada bem ... até ao limite de" (art. 18 n.os 6.2.2 b), 6.10.5 and 6.10.5.1 b); art.
  21 n.os 1.2, 2.15, 2.16, 3.2.2, 4.3, 5.3, 22.3 and 23.2; art. 24 n.º 2.6). Art. 24 n.º 7.5.2
  ("Por cada navio a mais, até ao máximo de") is worded like the page verbas; it is kept as a cap
  on the extra ships, being written information and not a certificate or copy.
* Art. 25 n.º 5.3.2: each access is priced by its own ordinal number (`accessFee`). The other
  reading, all accesses at the price of the bracket of their total (`accessFeeBracket`), is lower
  for some totals, but it is not followed despite art. 5 n.º 2: it would make 1001 accesses
  cheaper than 1000 (`accessFee_bracket_not_monotone`).
* Rounding, art. 25 n.º 14: "arredondados, por excesso ou por defeito, para a unidade decimal mais
  próxima", halves up. Read as the tenth of a euro (`roundDecima`); the other reading rounds to
  the euro (`roundEuro`, `halfReducedToEuro`; `confirmation_17_readings_differ`). The rule speaks
  of reductions "previstas nesta tabela", read as the whole table, so it is applied to every
  "reduzido a metade" of arts. 20-25 (`halfReduced`); the other reading: only the fees of art. 25.
  "É devido metade" (art. 18 n.º 6.13) and "50 %" (art. 25 n.º 1.7) are
  read as plain fractions, not reductions.
* No rounding is given for other amounts. The 10 % over an effective cost (art. 18 n.º 13.3.1,
  art. 25 n.º 5.6) is cut to the cent, the lower amount; the other percentages are exact.
* Art. 4: the four years end at 24 h of the corresponding day (Código Civil art. 279 c)). It is a
  duration: it does not move from a Sunday or holiday.
* Art. 18 n.º 2.4: n.º 2.3.2 (a marriage outside hours, the text of n.º 3.2 placed under "Perda")
  is not taken as a nationality procedure; read literally, "números anteriores" would include it.
* Art. 18 n.º 6.13: half of the base amount of the verba, without surcharges (`feeDue`).
* Art. 18 n.º 6.10.5.1 a): the fee includes one registration of acquisition, and the 125 euros
  count beyond it. The other reading of "Por cada registo" charges every one.
* Art. 20 n.º 7.1: "o emolumento do respectivo acto" is the amount of the act's own verba, without
  the further habilitações of n.º 1.1.10.1; the other reading adds 80 % of 73 euros for each.
* Art. 21 n.º 3.1 joins "não sejam lavrados na dependência de pedido de registo" and "não devam ser
  de lavrar oficiosamente" with "ou". N.º 1 a) is followed: either one puts the annotation in the
  fee of the registration.
* Art. 23 n.º 2.6: the 10 working days run from the day of the rejection; the text does not say.
  The other reading runs them from its notification (the caller then passes that day).
* Art. 24 n.º 2.6 applies to inscriptions and annotations, not to the matrículas of n.º 1. The
  annotations of n.º 3 are included; the other reading keeps the discount to n.º 2, where n.º 2.6
  sits.
* Art. 25 n.os 1.1 and 1.2: an initial registration asked after the 60 days is in neither; it is
  read as paying as a subsequent one (65 euros; 30 up to 50 cm³), as n.º 1.1 keeps its fee for a
  plate of the previous 60 days and n.º 1.2 is the only general fee left. Observation, not a
  finding: art. 5 n.º 1 excludes analogy, and art. 5 n.º 2 would point to the initial fee (55; 20).
* Art. 25 n.º 1.3: the 180 days run from the dealer's acquisition to the resale. The other reading
  runs them to the request for registration. They are time elapsed between two facts, and not a
  period for an act, so their end does not pass from a Sunday or holiday.
* Art. 25 n.os 1.5 and 1.6: up to 50 cm³, n.º 1.6 prevails over n.º 1.5
  (`ate50cm3_nameChange_readings_differ`).
* Facts left to judgment are Boolean inputs (e.g. "tratando-se de bem a que se refere o n.º 1.6
  do art. 25").
* Where the first item of a series is free ("por cada bem, além do primeiro") the caller says which
  kind the free first item is (`Holdings.first`); the statute does not say. N.º 6.10.5 has no
  partitioners: one good of the whole inheritance is free (`Holdings.merged`).

## Findings
* Art. 22 n.º 12 excepts from the refusal fee a number that the base gives as revoked. N.º 12:
  "Pela recusa, excepto no caso abrangido pelo n.º 6 do artigo 52.º do Código do Registo
  Comercial - (euro) 50." Código do Registo Comercial (DL 403/1986) art. 52 n.º 6: "[Revogado]."

## Left out
Art. 18 n.º 3.4 (what the fees of n.os 3.1 and 3.2 include) and n.º 3.5 (which conservatória
receives the fee); art. 18 n.º 11, art. 21 n.º 14, art. 22 n.º 22 and art. 25 n.º 9 ("emolumentos
pessoais" paid by the IRN: bookkeeping); art. 22 n.º 1 and art. 25 n.º 8 ("valor único"); art. 21
n.os 1 and 1.1 (what the fee includes; n.º 1 a) is used in `Art21.annotationFee`); art. 25 n.º 1.13
(inclusion); art. 23 n.º 8.1.1.1 beyond the 100 included accesses and n.º 8.2.3.1 above 1000
records (the text gives no price). Revoked verbas are not modelled.
-/

namespace Law.Acts.DL_322_A_2001.P001

open Law
open Law.Prazos (calendario dentroDeDiasUteis uteisEntre)

/-- `n` euros in cents. -/
def e (n : Int) : Cents := n * 100

/-- Minimum of two amounts (written with `if` so that `omega` can reason about it). -/
def cmin (a b : Int) : Int := if a ≤ b then a else b

/-- Maximum of two amounts. -/
def cmax (a b : Int) : Int := if a ≤ b then b else a

/-- Round cents to the nearest tenth of a euro, an exact half going up (art. 25 n.º 14, "unidade
decimal"). For non-negative amounts. -/
def roundDecima (x : Int) : Int := (x + 5) / 10 * 10

/-- The other reading of art. 25 n.º 14: round to the euro, an exact half going up. -/
def roundEuro (x : Int) : Int := (x + 50) / 100 * 100

/-- Half of an emolument as a "redução", in the tenth (art. 25 n.º 14). The exact half is rounded,
not a half already cut to the cent. -/
def halfReduced (x : Int) : Int := (x + 10) / 20 * 10

/-- `halfReduced` in the other reading, rounded to the euro. -/
def halfReducedToEuro (x : Int) : Int := (x + 100) / 200 * 100

/-- `x` plus the same amount again when urgent ("é devido o valor do emolumento correspondente ao ato"). -/
def urgentFee (urgent : Bool) (x : Int) : Int := if urgent then 2 * x else x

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

/-- Source: DL 322-A/2001 [anexo] art. 4 (vigor 2003-09-22). Whether the exemption norm that began
on `start` is still in force on `on`: the period ends at 24 h of the anniversary (Código Civil art.
279 c)), at the fourth at the latest. -/
def inForce (start on : Date) (shorterPeriodYears : Option Nat) (structural : Bool) : Bool :=
  decide (start ≤ on) &&
    match validityYears shorterPeriodYears structural with
    | none => true
    | some n => decide (on ≤ ⟨start.y + n, start.m, start.d⟩)

theorem validity_le_four (s : Option Nat) (b : Bool) (n : Nat)
    (h : validityYears s b = some n) : n ≤ 4 := by
  unfold validityYears at h
  cases b
  · cases s with
    | none => simp at h; omega
    | some k => simp at h; split at h <;> omega
  · simp at h

theorem structural_never_expires (start on : Date) (s : Option Nat) (h : start ≤ on) :
    inForce start on s true = true := by
  simp [inForce, validityYears, h]

/-- Four years from 1 January 2020: still in force on 1 January 2024, not on the 2nd. -/
theorem in_force_until_fourth_anniversary :
    inForce ⟨2020, 1, 1⟩ ⟨2024, 1, 1⟩ none false = true ∧
      inForce ⟨2020, 1, 1⟩ ⟨2024, 1, 2⟩ none false = false := by decide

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
def civilActFee : CivilAct → Int
  | .transcription => e 180
  | .nationalityAttribution => e 175
  | .acquisitionAdult => e 250
  | .acquisitionIncapaz | .marriageOutsideHours | .nameChange => e 200
  | .nationalityLoss | .heirsHabilitation => e 150
  | .marriage | .maintenanceOfAdultChildren | .familyHome => e 120
  | .marriageCertificateSupply | .prenupTypical | .judicialJustification | .documentRectification
  | .separationConversion | .agreementChange | .certificateSupply => e 100
  | .impedimentDispensation | .minorAuthorizationSupply => e 60
  | .prenupAtypical => e 160
  | .prenupRegistrationOtherEntity => e 30
  | .simpleRectification => e 40
  | .divorceByConsent => e 280
  | .divorceWithPartition => e 625
  | .partitionAndRegistry | .heirsHabilitationAndRegistry | .heirsPartitionAndRegistry => e 375
  | .surnameDeprivation | .surnameAuthorization | .onomasticOpinion => e 75
  | .heirsHabilitationAndPartition => e 425
  | .recordCertificate => e 20
  | .abonoCertificate => e 10
  | .negativeCertificate | .deedInformation => e 25
  | .nationalityCertificate => e 35
  | .incompleteProcessCertificate | .nameConsultation => e 50
  | .foreignDeedTranscription => e 45

/-- Nationality procedures of n.os 2.1 to 2.3.1 (those covered by n.º 2.4). N.º 2.3.2 is left out:
it is a marriage, the text of n.º 3.2 again; read literally, "números anteriores" would cover it. -/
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
rejection of a non-nationality act).

The half of n.º 6.13 is taken on the base amount of the verba: surcharges are not added. -/
def feeDue (a : CivilAct) : Outcome → Option Int
  | .concluded => some (civilActFee a)
  | .abandonedByParties => some (civilActFee a / 2)
  | .liminarRejection => if isNationalityProcedure a then some (civilActFee a) else none

/-- Kinds of goods in the partition surcharges. `ate50cm3`: the goods of art. 25 n.º 1.6
(ciclomotores, and motorcycles, tricycles and quadricycles up to 50 cm³). -/
inductive GoodKind where
  | immovableOrShare | movable | ate50cm3
  deriving DecidableEq, Repr

/-- Surcharge per good beyond the first: 30 euros per immovable, quota or share, 20 per movable, 15 per good of art. 25
n.º 1.6. -/
def goodSurcharge : GoodKind → Int
  | .immovableOrShare => e 30
  | .movable => e 20
  | .ate50cm3 => e 15

/-- Goods adjudicated to one partitioner, and the kind of the free first good. -/
structure Holdings where
  immovables : Nat
  movables : Nat
  ate50cm3 : Nat
  first : GoodKind

/-- Surcharge for the goods of one partitioner beyond the first. -/
def Holdings.extra (h : Holdings) : Int :=
  let imm := if h.first = .immovableOrShare then h.immovables - 1 else h.immovables
  let mov := if h.first = .movable then h.movables - 1 else h.movables
  let vehicles := if h.first = .ate50cm3 then h.ate50cm3 - 1 else h.ate50cm3
  goodSurcharge .immovableOrShare * imm + goodSurcharge .movable * mov
    + goodSurcharge .ate50cm3 * vehicles

/-- All the goods of an inheritance as one list, with a single free first good: n.º 6.10.5 speaks
of no partitioners. -/
def Holdings.merged (hs : List Holdings) : Holdings where
  immovables := (hs.map (·.immovables)).sum
  movables := (hs.map (·.movables)).sum
  ate50cm3 := (hs.map (·.ate50cm3)).sum
  first := (hs.head?.map (·.first)).getD .immovableOrShare

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.2.2 b) e 6.10.5 (vigor 2020-04-01). Total surcharge for goods beyond the
first of each partitioner, capped at 30 000 euros. -/
def goodsSurcharge (hs : List Holdings) : Int :=
  cmin (e 30000) (hs.foldl (fun acc h => acc + h.extra) 0)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.2, 6.2.1 e 6.2.2 (vigor 2020-04-01). Fee of a divorce/separation process
with partition (625 euros) or of the partition and registry alone (375 euros), including registrations of movables and of
the acquisition of immovables by one partitioner, plus 125 euros if the other partitioner also registers immovables, plus
the goods surcharge. -/
def divorcePartitionFee (partitionOnly otherAcquiresImmovables : Bool) (hs : List Holdings) : Int :=
  (if partitionOnly then civilActFee .partitionAndRegistry else civilActFee .divorceWithPartition)
    + (if otherAcquiresImmovables then e 125 else 0) + goodsSurcharge hs

/-- The procedures of n.os 6.10.1 to 6.10.4, the only ones to which n.º 6.10.5.2 adds 50 euros. -/
def isSimplifiedSuccession : CivilAct → Bool
  | .heirsHabilitation | .heirsHabilitationAndRegistry | .heirsHabilitationAndPartition
  | .heirsPartitionAndRegistry => true
  | _ => false

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 6.10.1 a 6.10.5.2 (vigor 2020-04-01). Fee of the
simplified succession: base amount; goods surcharge (n.os 6.10.5, 6.10.5.1 b)); 125 euros per
registration of acquisition beyond the included one (n.º 6.10.5.1 a)); 50 euros for husband and
wife (n.º 6.10.5.2).

`acquisitionRegistrations` counts all of them, the included one too. -/
def successionFee (a : CivilAct) (spouses : Bool) (acquisitionRegistrations : Nat)
    (hs : List Holdings) : Int :=
  civilActFee a + (if spouses && isSimplifiedSuccession a then e 50 else 0) +
    match a with
    | .heirsHabilitationAndRegistry => goodsSurcharge [Holdings.merged hs]
    | .heirsHabilitationAndPartition | .heirsPartitionAndRegistry =>
        e 125 * ((acquisitionRegistrations - 1 : Nat) : Int) + goodsSurcharge hs
    | _ => 0

/-- Habilitation and partition, three heirs with one property each: one registration is in the
425 euros and two are added. -/
example : successionFee .heirsHabilitationAndPartition false 3
    (List.replicate 3 ⟨1, 0, 0, .immovableOrShare⟩) = e 675 := by decide

/-- Habilitation and registry with the goods given in two lists: the second property still counts.
The 50 euros of husband and wife are not added to an act outside n.º 6.10. -/
example : successionFee .heirsHabilitationAndRegistry false 0
      (List.replicate 2 ⟨1, 0, 0, .immovableOrShare⟩) = e 405 ∧
    successionFee .nameChange true 0 [] = e 200 := by decide

/-- One consultation of a registry database (n.º 6.14): the lowest price of a certidão of that
kind of registry, and the two facts of n.º 6.14.2. -/
structure Consultation where
  lowestCertificateFee : Int
  validAccessCode : Bool
  paperCertificatePresented : Bool

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 6.14 (vigor 2020-04-01). Database consultations in
processes 6.1, 6.2, 6.2.1 and 6.10: each costs the lowest price of an online certidão (paper, if
there is no online one), even if the property is not described (n.º 6.14.1), unless there is a
valid access code or the paper certidão is presented (n.º 6.14.2). -/
def consultationFee (consultations : List Consultation) : Int :=
  ((consultations.filter fun c => !(c.validAccessCode || c.paperCertificatePresented)).map
    (·.lowestCertificateFee)).sum

/-- Two consultations, one with a valid access code: only the other is paid. -/
example : consultationFee [⟨e 10, true, false⟩, ⟨e 15, false, false⟩] = e 15 := by decide

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 7.1.1.1 e 7.1.1.1.1 (vigor 2020-04-01). Certidão of
a document or process: 30 euros up to 10 pages, plus 1 euro per page beyond the tenth, "até ao
limite de (euro) 150", read as the limit of the whole fee (art. 5 n.º 2: the lower). -/
def documentCertificateFee (pages : Nat) : Int :=
  cmin (e 150) (e 30 + e 1 * ((pages - 10 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 7.1.1.1 e 7.1.1.1.1 (vigor 2020-04-01). The other
reading: the 150 euros limit only what the extra pages add. -/
def documentCertificateFeeSurchargeCap (pages : Nat) : Int :=
  e 30 + cmin (e 150) (e 1 * ((pages - 10 : Nat) : Int))

theorem docFee_readings_differ :
    documentCertificateFee 200 ≠ documentCertificateFeeSurchargeCap 200 := by decide

theorem docFee_le_150 (p : Nat) : documentCertificateFee p ≤ e 150 := by
  unfold documentCertificateFee cmin e; split <;> omega

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 7.3 (vigor 2020-04-01). Uncertified photocopy: 1 euro per page or fraction
(pages counted with fractions already rounded up by the caller). -/
def photocopyFee (pages : Nat) : Int := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.º 13.1.1 (vigor 2020-04-01). Monthly electronic access: 250 euros per month,
the subscription being compulsorily for at least one year; the commitment for a subscription of `months` months. -/
def monthlyAccessCommitment (months : Nat) : Int := e 250 * ((if months < 12 then 12 else months : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.1.2 e 13.1.3 (vigor 2020-04-01). Electronic access for scientific or
genealogical research: 20 euros per period of three hours; paper information for the same purpose: 10 euros per hour.
Started periods/hours are counted as whole (a reading: the text says "por cada"). `minutes` of consultation. -/
def researchAccessFee (electronic : Bool) (minutes : Nat) : Int :=
  if electronic then e 20 * (ceilDiv minutes 180 : Nat) else e 10 * (ceilDiv minutes 60 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.2.1 e 13.2.2 (vigor 2020-04-01). Statistical access without identifying
persons: 100 euros national information, 30 euros at municipal level. -/
def statisticalAccessFee (national : Bool) : Int := if national then e 100 else e 30

/-- Source: DL 322-A/2001 [anexo] art. 18 n.os 13.3.1 e 13.3.2.1-13.3.2.3 (vigor 2020-04-01). Information service: for
scientific or statistical research needing special computing, the effective cost plus 10 %; for other lawful purposes
0,10 euros per person, 100 euros per half-yearly list or 200 euros per yearly list.

The 10 % is cut to the cent: the text gives no rounding rule. -/
inductive InfoService where
  | researchSpecial (effectiveCost : Int)
  | otherPerPerson (persons : Nat)
  | halfYearlyList | yearlyList

def infoServiceFee : InfoService → Int
  | .researchSpecial c => c + c / 10
  | .otherPerPerson n => 10 * (n : Int)
  | .halfYearlyList => e 100
  | .yearlyList => e 200

theorem abandoned_is_half (a : CivilAct) :
    feeDue a .abandonedByParties = some (civilActFee a / 2) := rfl

theorem liminar_full_for_nationality :
    feeDue .acquisitionAdult .liminarRejection = some (e 250) := by decide

/-- Rejection vs abandonment: for a nationality act, abandonment pays half while liminar rejection pays all. -/
theorem nationality_liminar_dearer_than_abandonment :
    feeDue .nationalityLoss .abandonedByParties = some (e 75) ∧ feeDue .nationalityLoss .liminarRejection = some (e 150) := by
  decide

theorem goodsSurcharge_le (hs : List Holdings) : goodsSurcharge hs ≤ e 30000 := by
  unfold goodsSurcharge cmin e; split <;> omega

theorem consultation_zero_with_all_codes (consultations : List Consultation)
    (h : ∀ c ∈ consultations, c.validAccessCode = true) : consultationFee consultations = 0 := by
  have hnone : (consultations.filter fun c =>
      !(c.validAccessCode || c.paperCertificatePresented)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro c hc
    simp [h c hc]
  rw [consultationFee, hnone]
  rfl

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
extra habilitations (n.º 1.1.10.1) are priced in `deedActFee`. -/
def actFee : DeedKind → Int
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
def goodsSurcharge (k : DeedKind) (goods : Nat) : Int :=
  match k with
  | .gift | .partition => cmin (e 800) (e 50 * (goods : Int))
  | _ => 0

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 1.1 e 1.1.10.1 (vigor 2007-01-18). Fee of one act in a deed, with the
73 euros for each habilitation beyond the first and the goods surcharge of n.º 1.2. -/
def deedActFee (a : DeedAct) : Int :=
  actFee a.kind + (if a.kind = .habilitation then e 73 * (a.extraHabilitations : Int) else 0)
    + goodsSurcharge a.kind a.goods

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.1 (vigor 2007-01-18). A deed's fee is charged "por cada acto titulado":
the sum of the fees of its acts. -/
def deedFee (acts : List DeedAct) : Int := (acts.map deedActFee).foldl (· + ·) 0

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 1.3 (vigor 2007-01-18). Distrate, resolution or revocation of a notarial act:
80 % of the emolument of that act, when no other amount is expressly provided (the revocation of a will has its own
n.º 1.1.14 and the caller must not use this for it). -/
def revocationFee (actEmolument : Int) : Int := actEmolument * 80 / 100

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 1.4 a 1.6 (vigor 2007-01-18). Public or international will, approval or opening
of a closed will: 150 euros; other loose instruments except protests: 37 euros; registration at the Conservatória dos
Registos Centrais of each deed or will: 9 euros. -/
inductive OtherInstrument where
  | will | looseInstrument | centralRegistry
  deriving DecidableEq, Repr

def instrumentFee : OtherInstrument → Int
  | .will => e 150 | .looseInstrument => e 37 | .centralRegistry => e 9

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 2.1, 2.2 e 3 (vigor 2007-01-18). Protest of credit instruments: 9 euros per
instrument; withdrawal of each title before protest: 9 euros; each notification of a registered holder under art. 99 of
the Código do Notariado: 45 euros. -/
inductive ProtestService where
  | protest | withdrawal | holderNotification
  deriving DecidableEq, Repr

def protestFee : ProtestService → Int
  | .protest => e 9 | .withdrawal => e 9 | .holderNotification => e 45

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 4.1, 4.2 e 4.4 (vigor 2007-01-18). Certificate (22 euros, translation-accuracy
certificates excepted: the caller does not use this for them) or first certificate after a deed (5 euros regardless of
pages), each increased by 50 % when urgency is requested. -/
def certificateFee (firstAfterDeed urgent : Bool) : Int :=
  let base := if firstAfterDeed then e 5 else e 22
  if urgent then base + base / 2 else base

/-- Source: DL 322-A/2001 [anexo] art. 20 n.os 4.5 a 4.7 e 6 (vigor 2007-01-18). Extract for publication: 23 euros; each
page or fraction of uncertified photocopy: 0,50 euros; written information on the protest book: 9 euros per title;
document registration: 29 euros. -/
inductive MiscService where
  | extract | photocopyPage | protestInformation | documentRegistration
  deriving DecidableEq, Repr

def miscFee : MiscService → Int
  | .extract => e 23 | .photocopyPage => 50 | .protestInformation => e 9 | .documentRegistration => e 29

/-- Source: DL 322-A/2001 [anexo] art. 20 n.º 7.1 e 7.2 (vigor 2007-01-18). Acts requested but not performed for reasons
attributable to the parties: 80 % of the emolument of the act (without the n.º 1.2 surcharge); for partition and gift
deeds (including proposal or acceptance of gift) plus half of the n.º 1.2 surcharge.

The act's amount is that of its own verba: the further habilitações of n.º 1.1.10.1 are not added
(the lower reading; the other adds 80 % of 73 euros for each). -/
def notPerformedFee (k : DeedKind) (goods : Nat) : Int :=
  actFee k * 80 / 100 +
    (match k with
     | .gift | .partition => halfReduced (goodsSurcharge k goods)
     | _ => 0)

theorem notPerformed_cheaper_than_performed_sale (g : Nat) :
    notPerformedFee .saleExchange g < deedActFee ⟨.saleExchange, g, 0⟩ := by
  simp [notPerformedFee, deedActFee, goodsSurcharge, actFee, e]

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
def cappedAddOn (unit : Int) (n : Nat) : Int := cmin (e 30000) (unit * (n : Int))

/-- Facts priced by a single amount (n.os 2.1, 2.7, 2.12, 2.17, 2.18). -/
inductive RegFact where
  | acquisitionAndMortgages | insolvencyOrSeizure | other | annexation | detachment
  | nonFractionation
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.1, 2.7, 2.12, 2.17 e 2.18 (vigor 2026-04-16). Base fee of the registration
of the fact. -/
def baseFee : RegFact → Int
  | .acquisitionAndMortgages => e 500
  | .insolvencyOrSeizure => e 100
  | .other => e 250
  | .annexation | .detachment => e 250
  | .nonFractionation => e 125

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 1.2 (vigor 2026-04-16). A fact concerning several
properties: whole fee for the first, plus 50 euros per additional property, up to 30 000 euros of
surcharge; for annexation (verba 2.17, not detachment) and the burden of non-fractionation (verba
2.18) the surcharge is due only from the third property on. -/
def multiPropertyFee (f : RegFact) (properties : Nat) : Int :=
  let free := match f with
    | .annexation | .nonFractionation => 2
    | _ => 1
  baseFee f + cappedAddOn (e 50) (properties - free)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.15, 3.2.2 e 3.2.3 (vigor 2026-04-16). 25 euros
per subordinate description, unit, lot or parcel, on the constitution (n.º 2.15) or when later
acts create or alter them (n.º 3.2.2, `laterAct`), capped as in n.º 1.2. A mere reproduction or
mention of reference marks is excepted from "o disposto no número anterior" (3.2.2) only. -/
def subordinateUnitsAddOn (units : Nat) (laterAct mereReproduction : Bool) : Int :=
  if laterAct && mereReproduction then 0 else cappedAddOn (e 25) units

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 2.16 e 2.16.1 (vigor 2026-04-16). Acquisition registration based on
habilitação de herdeiros, partilha of an estate or of conjugal property covering several properties: whole fee (`base`) for
the first property, plus 30 euros per additional property up to the limit of n.º 1.2. -/
def inheritanceAcquisitionFee (base : Int) (properties : Nat) : Int :=
  base + cappedAddOn (e 30) (properties - 1)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 2.16.2 (vigor 2026-04-16). Acquisition registrations based on partition of an
estate or of conjugal property requested together: the n.º 2.12 fee, plus 125 euros per registration beyond the first,
plus 30 euros per property beyond the first adjudicated to each partitioner (`propertiesPerPartitioner`). -/
def partitionRegistrationsFee (registrations : Nat) (propertiesPerPartitioner : List Nat) : Int :=
  baseFee .other + e 125 * ((registrations - 1 : Nat) : Int) +
    e 30 * ((propertiesPerPartitioner.map (· - 1)).foldl (· + ·) 0 : Nat)

/-- The annotations of n.º 3, and the one of art. 101 n.º 1 of the Código do Registo Predial. -/
inductive Annotation where
  | toDescription (officiousOrOnRequest : Bool)
  | toInscription (officiousOrExtinctive : Bool)
  | art101n1

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 1 a), 2.12, 3.1, 3.2 e 3.2.1 (vigor 2026-04-16). To
the description: 60 euros, nothing if ex officio or on a registration request (n.º 1 a)). To the
inscription: 100 euros, halved (a "redução") if ex officio or of an extinguishing fact. Under art.
101 n.º 1 of the Código do Registo Predial: the 250 euros of n.º 2.12. -/
def annotationFee : Annotation → Int
  | .toDescription true => 0
  | .toDescription false => e 60
  | .toInscription reduced => if reduced then halfReduced (e 100) else e 100
  | .art101n1 => baseFee .other

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 4.1 a 4.4 (vigor 2026-04-16). Justification process including all resulting
registrations: 400 euros, or 250 euros if only to cancel burdens or charges; 50 euros per additional property (limit of
n.º 1.2); opposition 100 euros. Whether the cancellation-only reduction also lifts the per-property surcharge is not said;
the surcharge is added in both cases. -/
def justificationFee (cancellationOnly : Bool) (properties : Nat) (oppositions : Nat) : Int :=
  (if cancellationOnly then e 250 else e 400) + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 5.1 a 5.3 (vigor 2026-04-16). Rectification process including all resulting
registrations: 250 euros, 50 euros per additional property (limit of n.º 1.2), opposition 100 euros. -/
def rectificationFee (properties : Nat) (oppositions : Nat) : Int :=
  e 250 + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 5.5 (vigor 2026-04-16). Rectification under arts. 124 and 125 of the Código
do Registo Predial: the emoluments of the registration acts performed as a result (an input). -/
def rectificationUnderArt124Fee (resultingActsFees : Int) : Int := resultingActsFees

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 6 (vigor 2026-04-16). Urgency: the emolument of the act is due again. -/
def urgencyFee (urgent : Bool) (actFee : Int) : Int := urgentFee urgent actFee

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 11 e 11.1 (vigor 2026-04-16). Withdrawal: 20 euros; 100 euros for withdrawal
of a justification or rectification process other than under arts. 124 and 125 of the Código do Registo Predial. -/
def withdrawalFee (justificationOrRectification under124or125 : Bool) : Int :=
  if justificationOrRectification && !under124or125 then e 100 else e 20

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 12 e 12.1 (vigor 2026-04-16). Refusal: 50 euros, except in the cases of
art. 73 n.º 8 of the Código do Registo Predial; if the emolument of the act is lower, that emolument is due instead. -/
def refusalFee (art73n8 : Bool) (actEmolument : Int) : Int :=
  if art73n8 then 0 else cmin (e 50) actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 4.5 e 5.4 (vigor 2026-04-16). Liminar rejection of a justification or
rectification: the amount charged is refunded except an amount equal to the refusal fee. -/
def liminarRefund (charged : Int) : Int := charged - refusalFee false charged

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 13 (vigor 2026-04-16). Ex officio supplying of deficiencies under art. 73
n.os 2, 3, 7 or 8 of the Código do Registo Predial: 30 euros. -/
def officiousSupplyFee : Int := e 30

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 18.1 a 18.3 (vigor 2026-04-16). Deposit of documents on predialonline: 20
euros for authenticated private documents titling registrable acts and for documents with creditor's consent to cancel a
mortgage; 15 euros for a document deposited later to be associated with an earlier deposit. -/
inductive Deposit where
  | authenticatedDocument | mortgageCancellationConsent | laterAssociation
  deriving DecidableEq, Repr

def depositFee : Deposit → Int
  | .authenticatedDocument => e 20 | .mortgageCancellationConsent => e 20 | .laterAssociation => e 15

/-- Source: DL 322-A/2001 [anexo] art. 21 n.os 19.1 e 19.2 (vigor 2026-04-16). Renewal of the access code: 5 euros online,
10 euros verbally at a registry service. -/
def codeRenewalFee (online : Bool) : Int := if online then e 5 else e 10

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 21 (vigor 2026-04-16). Extraordinary procedure for regularising the registry
situation of property of the State, public institutes, autonomous regions and local authorities: 550 euros. -/
def stateRegularisationFee : Int := e 550

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 22 (vigor 2026-04-16). Special justification procedure including all resulting
registrations: 200 euros, 50 euros per additional property (limit of n.º 1.2), opposition 100 euros; on liminar rejection
the amount charged is refunded except a value equal to the refusal fee (`liminarRefund`). -/
def specialJustificationFee (properties oppositions : Nat) : Int :=
  e 200 + cappedAddOn (e 50) (properties - 1) + e 100 * (oppositions : Int)

/-- Source: DL 322-A/2001 [anexo] art. 21 n.º 23 (vigor 2026-04-16). Special registration procedure including all resulting
registrations: 250 euros, 50 euros per additional property (limit of n.º 1.2); ex officio supplying of deficiencies 30
euros; if declared ended the amount charged is refunded except a value equal to the refusal fee (`liminarRefund`). -/
def specialRegistrationFee (properties : Nat) : Int := e 250 + cappedAddOn (e 50) (properties - 1)

theorem addOn_le (u : Int) (n : Nat) : cappedAddOn u n ≤ e 30000 := by
  unfold cappedAddOn cmin e; split <;> omega

theorem multiProperty_one_is_base (f : RegFact) : multiPropertyFee f 1 = baseFee f := by
  cases f <;> rfl

/-- Annexation: the first two properties are free of surcharge, a third costs 50 euros more. -/
theorem annexation_third_property :
    multiPropertyFee .annexation 2 = e 250 ∧ multiPropertyFee .annexation 3 = e 300 := by
  decide

/-- Detachment has no such exception: the second property already pays. -/
example : multiPropertyFee .detachment 2 = e 300 := by decide

/-- An annotation to the description made ex officio or on a registration request, one of art.
101 n.º 1, and the units of a constitution that reproduces inscriptions. -/
example : annotationFee (.toDescription true) = 0 ∧ annotationFee .art101n1 = e 250 ∧
    subordinateUnitsAddOn 10 false true = e 250 := by decide

theorem refusal_never_above_act (art : Bool) (a : Int) (h : 0 ≤ a) : refusalFee art a ≤ a := by
  unfold refusalFee cmin e
  (repeat' split) <;> omega

theorem refusal_at_most_fifty (art : Bool) (a : Int) : refusalFee art a ≤ e 50 := by
  unfold refusalFee cmin e; (repeat' split) <;> omega

/-- When the justification fee is refunded on liminar rejection, the registry keeps exactly 50 euros. -/
theorem liminarRefund_keeps_fifty : e 400 - liminarRefund (e 400) = e 50 := by decide

/-- The annotation to the inscription reduced to half is cheaper than the full one. -/
theorem annotation_halving :
    annotationFee (.toInscription true) < annotationFee (.toInscription false) := by decide

/-- The extinguishing-fact half applies only to the 100-euro annotation fee, not to the
subordinate-unit surcharge. -/
theorem unit_surcharge_independent_of_halving :
    subordinateUnitsAddOn 10 false false = e 250 ∧
      annotationFee (.toInscription true) = e 50 := by decide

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
def factFee : Fact → Int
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
def multiFactFee (fees : List Int) : Int :=
  let top := fees.foldl cmax 0
  let total := fees.foldl (· + ·) 0
  top + (total - top) / 2

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 3, 4, 4.1 (vigor 2024-01-04). Registration by simple deposit: 100 euros,
except registration of accounts (`none`: no fee is fixed by this article); annotation to an inscription: 80 euros, or 100
euros for the registration of cessation of functions of officers, representatives, liquidators, insolvency administrators,
statutory auditors and judicial administrators. -/
def depositFee (isAccounts : Bool) : Option Int := if isAccounts then none else some (e 100)

def annotationFee (cessationOfFunctions : Bool) : Int := if cessationOfFunctions then e 100 else e 80

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 5.1, 5.2, 6, 6.1, 6.3 (vigor 2024-01-04). Justification process 200 euros
(simplified 150 euros); rectification under arts. 85 and 86 of the Código do Registo Comercial costs the emoluments of the
resulting registration acts, up to 250 euros; any other rectification 250 euros; opposition 100 euros. -/
def justificationFee (simplified : Bool) : Int := if simplified then e 150 else e 200

def rectificationUnderArt85Fee (resultingActsFees : Int) : Int := cmin (e 250) resultingActsFees

def rectificationOtherFee : Int := e 250

def oppositionFee : Int := e 100

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 12 (vigor 2024-01-04). Refusal of a registration: 50 euros, except in the case
of art. 52 n.º 6 of the Código do Registo Comercial (no fee). No "lower of" rule, unlike art. 21
n.º 12.1.

The base gives that art. 52 n.º 6 as revoked (see Findings). -/
def refusalFee (art52n6 : Bool) : Int :=
  if art52n6 then 0 else e 50

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 6.2 (vigor 2024-01-04). On liminar rejection the amount charged is refunded
except a value equal to the refusal fee (50 euros). -/
def liminarRefund (charged : Int) : Int := charged - refusalFee false

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 7 a 9 (vigor 2024-01-04). Administrative procedure of dissolution or of
liquidation of commercial entities: 350 euros, increased by 50 % when started ex officio; special procedure of immediate
extinction: 300 euros. -/
def administrativeProcedureFee (ex_officio : Bool) : Int := if ex_officio then e 350 + e 350 / 2 else e 350

def immediateExtinctionFee : Int := e 300

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 10 a 12 (vigor 2024-01-04). Urgency: the emolument of the act again;
withdrawal 20 euros; refusal 50 euros (not in the case of art. 52 n.º 6 of the Código do Registo Comercial). -/
def urgencyFee (urgent : Bool) (actFee : Int) : Int := urgentFee urgent actFee

def withdrawalFee : Int := e 20

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 13.1 a 13.3, 13.6 a 13.8 (vigor 2024-01-04). Negative certificate 20 euros;
certificate or photocopy of registry acts 30 euros; confirmation of the content of a certificate 10 euros; certificate of
the constitutive act and statutes of an immediate association 15 euros; written information 11 euros; uncertified
photocopy 1 euro per page. -/
inductive Certificate where
  | negative | registryActs | confirmation | immediateAssociation | writtenInformation
  deriving DecidableEq, Repr

def certificateFee : Certificate → Int
  | .negative => e 20 | .registryActs => e 30 | .confirmation => e 10
  | .immediateAssociation => e 15 | .writtenInformation => e 11

def photocopyFee (pages : Nat) : Int := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.4 (vigor 2024-01-04). Subscription to the service of art. 75 n.º 5 of the
Código do Registo Comercial: 25, 40, 60 or 70 euros for one, two, three or four years (`none` for other durations). -/
def subscriptionFee (years : Nat) : Option Int :=
  match years with
  | 1 => some (e 25) | 2 => some (e 40) | 3 => some (e 60) | 4 => some (e 70) | _ => none

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 13.5 e 13.5.1 (vigor 2024-01-04). Certificate or
photocopy of documents: 30 euros up to 10 pages, plus 1 euro per page more, "até ao limite de
(euro) 150", read as the limit of the whole fee (art. 5 n.º 2: the lower). -/
def documentCertificateFee (pages : Nat) : Int :=
  cmin (e 150) (e 30 + e 1 * ((pages - 10 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 22 n.os 13.5 e 13.5.1 (vigor 2024-01-04). The other
reading: the 150 euros limit only what the extra pages add. -/
def documentCertificateFeeSurchargeCap (pages : Nat) : Int :=
  e 30 + cmin (e 150) (e 1 * ((pages - 10 : Nat) : Int))

theorem docFee_readings_differ :
    documentCertificateFee 200 ≠ documentCertificateFeeSurchargeCap 200 := by decide

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.9 (vigor 2024-01-04). A fee for a certificate or photocopy collected when
requested is refunded if its issue is refused. -/
def certificateRefund (collectedAtRequest refused : Bool) (fee : Int) : Int :=
  if collectedAtRequest && refused then fee else 0

/-- Source: DL 322-A/2001 [anexo] art. 22 n.º 13.10 (vigor 2024-01-04). Non-certified information on the European
e-Justice Portal: 5 euros (registration data), 8 euros (updated articles of association), 5 euros (annual accounts), 10
euros (any other registered fact or filed document). -/
inductive PortalInfo where
  | registration | articles | accounts | other
  deriving DecidableEq, Repr

def portalFee : PortalInfo → Int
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

def procedureFee : Procedure → Int
  | .auditorAppointment => e 120 | .liquidatorRemoval => e 150 | .specialCertificates => e 250
  | .notification => e 150 | .depositRequest => e 150 | .depositOpposition => e 150 | .officiousSupply => e 30

theorem multiFact_two (a b : Int) (ha : 0 ≤ a) (_hb : 0 ≤ b) :
    multiFactFee [a, b] = cmax a b + (cmin a b) / 2 := by
  simp [multiFactFee, List.foldl, cmax, cmin]
  split <;> split <;> omega

/-- Two facts never cost more than their separate fees added, nor less than the larger of the
two. -/
theorem multiFact_two_between (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    cmax a b ≤ multiFactFee [a, b] ∧ multiFactFee [a, b] ≤ a + b := by
  rw [multiFact_two a b ha hb]
  unfold cmax cmin
  (repeat' split) <;> omega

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
def certificateRequestFee (urgent : Bool) : Int := urgentFee urgent (e 75)

def invalidationFee : Int := e 15

def tradeNameFee : Int := e 60

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 2.4 e 2.5 (vigor 2015-11-01). Withdrawal of the request, or its rejection,
gives no refund. -/
def certificateRefund (_withdrawnOrRejected : Bool) : Int := 0

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 2.6 (vigor 2015-11-01). After a rejection (n.º 2.5)
the amount paid may be transferred, once only, to a new request of the same applicant filed on
`pedido`, within at most 10 working days.

The days run from `indeferimento`, the day of the rejection (a reading: the text does not say). A
request before it is not a new one. -/
def paymentTransferable (rejected alreadyTransferred sameApplicant : Bool)
    (indeferimento pedido : Date) : Bool :=
  rejected && !alreadyTransferred && sameApplicant && decide (indeferimento ≤ pedido) &&
    dentroDeDiasUteis calendario.biz indeferimento 10 pedido

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 3 (vigor 2015-11-01). Inscription in the central file of legal persons: 20 euros
for entities subject to commercial registration; 50 euros for others, and for tax identification of foreign legal persons
not habitually active in Portugal, its alteration or cancellation. -/
def fcpcFee (subjectToCommercialRegistry : Bool) : Int := if subjectToCommercialRegistry then e 20 else e 50

/-- Registry of religious legal persons and canonical legal persons (n.º 6). -/
inductive ReligiousAct where
  | inscription | cancellationAnnotation | otherAnnotation | withdrawalOfInscription
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 6.1 a 6.6 (vigor 2015-11-01). Inscription 60 euros,
cancellation annotation 40, other annotations 25, withdrawal of the inscription request 60;
urgency "na realização do registo" the value again, so not on a withdrawal; plus the n.º 3.1 fee
(20 euros) when due. -/
def religiousFee (a : ReligiousAct) (urgent fcpcDue : Bool) : Int :=
  urgentFee (urgent && decide (a ≠ .withdrawalOfInscription)) (match a with
    | .inscription => e 60 | .cancellationAnnotation => e 40 | .otherAnnotation => e 25
    | .withdrawalOfInscription => e 60) + (if fcpcDue then e 20 else 0)

/-- A withdrawal asked as urgent registers nothing: it is not doubled. -/
example : religiousFee .withdrawalOfInscription true false = e 60 := by decide

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 7.1, 7.2 e 7.5 (vigor 2015-11-01). Certificate or copy of computer registry and
documents: 10 euros, 5 euros when requested by religious legal persons; written information 5,50 euros. -/
def certificateFee (religiousRequester : Bool) : Int := if religiousRequester then e 5 else e 10

def writtenInformationFee : Int := 550

/-- Source: DL 322-A/2001 [anexo] art. 23 n.º 8.1.1.1 (vigor 2015-11-01). Online consultation of the FCPC database: monthly
subscription of 600 euros including up to 100 useful accesses (the text prices no further accesses). -/
def onlineSubscriptionFee (months : Nat) : Int := e 600 * (months : Int)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.2.1, 8.2.2 e 8.2.3.1 (vigor 2015-11-01). Whole copy of the file 10 000 euros;
monthly update 600 euros; partial electronic copy up to 1000 records 1000 euros. -/
inductive Copy where
  | wholeFile | monthlyUpdate | partialElectronicUpTo1000
  deriving DecidableEq, Repr

def copyFee : Copy → Int
  | .wholeFile => e 10000 | .monthlyUpdate => e 600 | .partialElectronicUpTo1000 => e 1000

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.3.1 e 8.3.2 (vigor 2015-11-01). Partial paper copy: 1500 euros up to 1000
records, plus 750 euros for each additional 1000 records or fraction. -/
def paperCopyFee (records : Nat) : Int :=
  e 1500 + e 750 * (ceilDiv (records - 1000) 1000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 23 n.os 8.4.1 e 8.4.2 (vigor 2015-11-01). Statistical information: 500 euros national
level, 150 euros municipal level. -/
def statisticsFee (national : Bool) : Int := if national then e 500 else e 150

theorem paperCopy_boundary : paperCopyFee 1000 = e 1500 ∧ paperCopyFee 1001 = e 2250 := by decide

theorem paperCopy_monotone (a b : Nat) (h : a ≤ b) : paperCopyFee a ≤ paperCopyFee b := by
  unfold paperCopyFee ceilDiv e
  have : (a - 1000 + 1000 - 1) / 1000 ≤ (b - 1000 + 1000 - 1) / 1000 := by omega
  omega

theorem transfer_only_once (rejected same : Bool) (indeferimento pedido : Date) :
    paymentTransferable rejected true same indeferimento pedido = false := by
  simp [paymentTransferable]

/-- Rejected on Friday, 30 October 2026: the 10 working days end on Friday, 13 November. -/
theorem transfer_deadline :
    [13, 14, 15].map (fun d =>
        paymentTransferable true false true ⟨2026, 10, 30⟩ ⟨2026, 11, d⟩) =
      [true, false, false] := by
  decide +kernel

/-- Up to Saturday the 14th there are still only 10 working days, so a request of that day is late
although a count of the days up to it gives 10. -/
example : uteisEntre calendario.biz (⟨2026, 10, 30⟩ : Date).toDays
      (⟨2026, 11, 14⟩ : Date).toDays = 10 ∧
    paymentTransferable true false true ⟨2026, 10, 30⟩ ⟨2026, 11, 14⟩ = false := by
  decide +kernel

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

def actFee : Act → Int
  | .matricula => e 50 | .inscription => e 150 | .inscriptionSpecial => e 100 | .priorAcquisition => e 80
  | .transcribedInscription => e 60 | .art89f => e 60 | .cancellationAnnotation => e 80 | .otherAnnotation => e 50

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 1.1 e 2.6 (vigor 2015-11-01). A fact concerning
several ships: whole fee for the first, plus 50 % of the registration emolument for each ship more,
the surcharge capped at 5000 euros. A matrícula is paid "por cada matrícula de navio" (n.º 1.1):
n.º 2.6 is under "Inscrições e averbamentos". Applied to the annotations of n.º 3 too. -/
def multiShipFee (a : Act) (ships : Nat) : Int :=
  if a = .matricula then actFee a * (ships : Int)
  else actFee a + cmin (e 5000) (actFee a / 2 * ((ships - 1 : Nat) : Int))

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 4, 5 e 6 (vigor 2015-11-01). Urgency: the emolument of the act again;
withdrawal of the registration request 20 euros; refusal 50 euros. -/
def urgencyFee (urgent : Bool) (actEmolument : Int) : Int := urgentFee urgent actEmolument

def withdrawalFee : Int := e 20

def refusalFee : Int := e 50

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.1 a 7.2.2 (vigor 2015-11-01). Negative certificate 20 euros; certificate or
photocopy of registry acts 20 euros for one ship plus 10 euros for each ship more. -/
def negativeCertificateFee : Int := e 20

def registryActsCertificateFee (ships : Nat) : Int := e 20 + e 10 * ((ships - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.3.1 e 7.3.2 (vigor 2015-11-01). Certificate or photocopy of documents: 20
euros up to nine pages, plus 1 euro for each page from the tenth. -/
def documentCertificateFee (pages : Nat) : Int := e 20 + e 1 * ((pages - 9 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 7.4 (vigor 2015-11-01). Confirmation of the content of a certificate or
photocopy: the emolument of its issue, reduced to half (in the tenth, art. 25 n.º 14). -/
def confirmationFee (issueFee : Int) : Int := halfReduced issueFee

/-- Source: DL 322-A/2001 [anexo] art. 24 n.os 7.5.1, 7.5.2 e 7.6 (vigor 2015-11-01). Written information: 11 euros for one
ship plus 11 euros for each ship more, the surcharge capped at 800 euros; uncertified photocopy 1 euro per page. -/
def writtenInformationFee (ships : Nat) : Int := e 11 + cmin (e 800) (e 11 * ((ships - 1 : Nat) : Int))

def photocopyFee (pages : Nat) : Int := e 1 * (pages : Int)

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 7.7 (vigor 2015-11-01). Fee of a certificate or photocopy collected at the
request is refunded if its issue is refused. -/
def certificateRefund (collectedAtRequest refused : Bool) (fee : Int) : Int :=
  if collectedAtRequest && refused then fee else 0

/-- Source: DL 322-A/2001 [anexo] art. 24 n.º 8 (vigor 2015-11-01). Ex officio supplying of deficiencies under art. 73 n.os
2, 3 or 7 of the Código do Registo Predial: 30 euros. -/
def officiousSupplyFee : Int := e 30

theorem multiShip_cap_except_matricula (a : Act) (n : Nat) (h : a ≠ .matricula) :
    multiShipFee a n ≤ actFee a + e 5000 := by
  simp only [multiShipFee, if_neg h]
  unfold cmin e
  split <;> omega

/-- The matrícula of three ships is paid three times in full. -/
example : multiShipFee .matricula 3 = e 150 := by decide

/-- A certificate of documents of exactly nine pages costs the base fee; the tenth page already costs 1 euro more
(here the tenth page is itself "a mais"), unlike art. 18 n.º 7.1.1.1 where ten pages are still included. -/
theorem docs_tenth_page : documentCertificateFee 9 = e 20 ∧ documentCertificateFee 10 = e 21 := by decide

/-- On a whole number of euros the half is already in tenths: nothing is rounded. -/
theorem confirmation_whole_euro_exact (n : Nat) :
    confirmationFee (e (n : Int)) = 50 * (n : Int) := by
  unfold confirmationFee halfReduced e
  omega

theorem confirmation_le_issue (f : Int) (h : 0 ≤ f) : confirmationFee f ≤ f := by
  unfold confirmationFee halfReduced
  omega

end Art24

/-! ## Art. 25 — registo de automóveis -/

namespace Art25

/-- Vehicle class: ordinary, or `ate50cm3`: ciclomotor, or motorcycle, tricycle or quadricycle up
to 50 cm³ (n.º 1.6). -/
inductive VehicleClass where
  | ordinary | ate50cm3
  deriving DecidableEq, Repr

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.1 a 1.3 e 1.5 a 1.6.2 (vigor 1900-01-01). Initial
registration (first plate in the previous 60 days) 55 euros (up to 50 cm³: 20); subsequent 65
(30); resale by a dealer within 180 days of its acquisition: 30; change of name, firm, residence
or seat: 35. For up to 50 cm³, n.º 1.6 is read as prevailing over n.º 1.5.

An initial registration asked after the 60 days pays as a subsequent one, and `daysToResale` runs
to the resale: both are readings (see the header). -/
def registrationFee (cls : VehicleClass) (initialWithin60Days nameOrResidenceChange : Bool)
    (resaleByDealer : Bool) (daysToResale : Nat) : Int :=
  match cls with
  | .ate50cm3 => if initialWithin60Days then e 20 else e 30
  | .ordinary =>
    if nameOrResidenceChange then e 35
    else if initialWithin60Days then e 55
    else if resaleByDealer && decide (daysToResale ≤ 180) then e 30
    else e 65

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.5 e 1.6 (vigor 1900-01-01). Alternative reading: n.º 1.5 (name change
35 euros) prevails over n.º 1.6.2 also up to 50 cm³. -/
def registrationFeeNameFirst (cls : VehicleClass) (initialWithin60Days nameOrResidenceChange : Bool)
    (resaleByDealer : Bool) (days : Nat) : Int :=
  if nameOrResidenceChange then e 35 else registrationFee cls initialWithin60Days false resaleByDealer days

theorem ate50cm3_nameChange_readings_differ :
    registrationFee .ate50cm3 false true false 0 ≠
      registrationFeeNameFirst .ate50cm3 false true false 0 := by decide

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.4 (vigor 1900-01-01). The buyer owes the dealer the emolument the dealer
paid for the registration in the dealer's favour under n.º 1.2 (65 euros). -/
def dealerReimbursement : Int := e 65

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.7 (vigor 1900-01-01). Reservation of property, or its cancellation: 50 % of
the subsequent registration fee (n.os 1.2, 1.3 or 1.6.2); read as a fraction, not a "redução". -/
def reservationFee (subsequentFee : Int) : Int := subsequentFee / 2

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.8 e 1.9 (vigor 1900-01-01). Registration requested late: an amount equal
to the emolument is added; several vehicles: 50 % of the emolument for each vehicle after the first. -/
def lateAndMultiFee (emolument : Int) (late : Bool) (vehicles : Nat) : Int :=
  (if late then 2 * emolument else emolument) + emolument / 2 * ((vehicles - 1 : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 1.10, 1.11 e 1.11.1 (vigor 1900-01-01). Withdrawal 20 euros, refusal 25
euros; if the emolument of the requested act is lower, that emolument is due instead. -/
def withdrawalFee (actEmolument : Int) : Int := cmin (e 20) actEmolument

def refusalFee (actEmolument : Int) : Int := cmin (e 25) actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 1.12 (vigor 1900-01-01). Ex officio supplying of deficiencies under art. 42-A
n.os 2 and 3 of Decreto 55/75: 10 euros. -/
def officiousSupplyFee : Int := e 10

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 2.1 a 2.4.2 (vigor 1900-01-01). Certificate with
certification of another fact 17 euros; confirmation of content: the emolument of the issue
reduced to half (in the tenth, n.º 14); second copy or replacement of a registration certificate
30; written information on the current owner and charges 5, on previous owners 7. -/
def certificationFee : Int := e 17

def certificateConfirmationFee (issueFee : Int) : Int := halfReduced issueFee

def registrationCertificateCopyFee : Int := e 30

def informationFee (previousOwners : Bool) : Int := if previousOwners then e 7 else e 5

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Urgency: the emolument of the act again. -/
def urgencyFee (urgent : Bool) (actEmolument : Int) : Int := urgentFee urgent actEmolument

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.1.1 e 5.2.1 (vigor 1900-01-01). Typical information for scientific or
statistical research: 100 euros per set of 500 000 plates or part on paper, 50 euros electronically. -/
def researchInformationFee (paper : Bool) (plates : Nat) : Int :=
  (if paper then e 100 else e 50) * (ceilDiv plates 500000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.3.1 e 5.3.2 (vigor 1900-01-01). What the accesses
of a month add to the 150 euros subscription (`subscriptionCommitment`, not summed here): 1 euro up
to 1000, 0,90 from 1001 to 5000, 0,80 to 50 000, 0,50 to 100 000, 0,30 above. Read marginally: each
access is priced by its own ordinal number. -/
def accessFee (accesses : Nat) : Int :=
  100 * (min accesses 1000 : Nat) + 90 * (min accesses 5000 - min accesses 1000 : Nat)
    + 80 * (min accesses 50000 - min accesses 5000 : Nat) + 50 * (min accesses 100000 - min accesses 50000 : Nat)
    + 30 * (accesses - min accesses 100000 : Nat)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 5.3.2 (vigor 1900-01-01). Alternative reading: all accesses of the month are
charged at the price of the bracket their total falls in. -/
def accessFeeBracket (accesses : Nat) : Int :=
  (accesses : Int) * (if accesses ≤ 1000 then 100 else if accesses ≤ 5000 then 90 else if accesses ≤ 50000 then 80
    else if accesses ≤ 100000 then 50 else 30)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 5.3.1 (vigor 1900-01-01). Commitment of a subscription of `months` months,
at least six. -/
def subscriptionCommitment (months : Nat) : Int := e 150 * ((if months < 6 then 6 else months : Nat) : Int)

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 5.4.1, 5.5.1 e 5.6 (vigor 1900-01-01). Partial copies of the database:
electronic 300 euros per set of 500 plates or part, paper 2000 euros per set; information needing special computing: the
effective cost plus 10 %. -/
def partialCopyFee (paper : Bool) (plates : Nat) : Int :=
  (if paper then e 2000 else e 300) * (ceilDiv plates 500 : Nat)

/-- N.º 5.6: the 10 % is cut to the cent; the text gives no rounding rule. -/
def specialInformationFee (effectiveCost : Int) : Int := effectiveCost + effectiveCost / 10

/-- Source: DL 322-A/2001 [anexo] art. 25 n.os 6 e 7 (vigor 1900-01-01). Justification process 100 euros; instruction and
decision of the special rectification process 125 euros. -/
def justificationFee : Int := e 100

def rectificationFee : Int := e 125

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 14 (vigor 1900-01-01). Amounts resulting from
emolumentary reductions are rounded to the nearest tenth of a euro ("unidade decimal"), an exact
half rounding up. -/
def reducedAmountRounded (x : Int) : Int := roundDecima x

/-- Source: DL 322-A/2001 [anexo] art. 25 n.º 4.1 (vigor 1900-01-01). Intermediation: 5 euros for
each remessa of requests and documents (the dots after the amount are the table's leaders). -/
def remessaFee (remessas : Nat) : Int := e 5 * (remessas : Int)

theorem accessFee_monotone (a b : Nat) (h : a ≤ b) : accessFee a ≤ accessFee b := by
  unfold accessFee; omega

theorem accessFee_bracket_not_monotone : accessFeeBracket 1001 < accessFeeBracket 1000 := by decide

theorem accessFee_1000_1001 : accessFee 1000 = 100000 ∧ accessFee 1001 = 100090 := by decide

theorem rounding_half_up :
    reducedAmountRounded 525 = 530 ∧ reducedAmountRounded 524 = 520 := by decide

/-- The confirmation of a 17-euro certificate: 8,50 euros in the tenth, 9 to the euro. -/
theorem confirmation_17_readings_differ :
    certificateConfirmationFee (e 17) = 850 ∧ halfReducedToEuro (e 17) = e 9 := by decide

/-- The reservation fee for an ordinary subsequent registration is not rounded: 32,50 euros. -/
theorem reservation_ordinary : reservationFee (e 65) = 3250 := by decide

theorem dealer_resale_cheaper :
    registrationFee .ordinary false false true 180 = e 30 ∧ registrationFee .ordinary false false true 181 = e 65 := by
  decide

theorem refusal_le (a : Int) : refusalFee a ≤ e 25 := by unfold refusalFee cmin e; split <;> omega

theorem initial_cheaper_than_subsequent (c : VehicleClass) :
    registrationFee c true false false 0 < registrationFee c false false false 0 := by cases c <;> decide

end Art25

end Law.Acts.DL_322_A_2001.P001
