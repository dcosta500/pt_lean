import Law.Common

/-!
# Portaria 996/98 (tabelas de emolumentos dos registos e do notariado), part 13

The annex contains several tables, each with its own article numbering, so the same article number recurs. Every
docstring names the table after the citation.

## Validity
DL 322-A/2001 [decreto] art. 2 n.º 1 b) revoked Portaria 996/98 from 2002-01-01 (art. 6), «excepto
nas disposições relativas aos emolumentos pessoais e respectivas regras de distribuição». Art. 4
keeps those rules in force, «com as necessárias adaptações». The DB prints the whole text as in
force.
* Kept, because the tables call these emoluments personal: registo civil 11 n.º 6 and 16; registo
  predial 16; registo comercial 20; registo de navios 16; notariado 4 n.º 3 and 16 (notariado 20
  n.º 1).
* Revoked: everything else in this module, which formalizes the text before the revocation.

## Articles formalized
* Registo civil: 11 (certidões), 16 (personal emoluments and their split).
* Registo predial: 2 (inscrição), 8 (urgência), 10 (certidões), 16 (requerimento, processo pré-registral).
* Registo comercial: 1 (inscrição), 2 (reductions of the value emolument), 8 (urgência), 10 (certidões),
  20 (requerimento), 22 (reductions and exemptions), 23 (caps per act).
* Registo de navios: 1 (inscrição), 7 (urgência), 10 (certidões), 16 (requerimento).
* RNPC: 3 (inscrição, capital-based supplement).
* Notariado: 1 (value of notarial acts), 4 (escrituras, testamentos, actas), 5 (value emolument, partilhas and
  doações), 6 (protesto), 8 (certidões), 16 (acts outside regular hours).

## Modelling choices and readings
* Money amounts are `Nat` in units of 1/10000 escudo (`esc n = n * 10000`), so 1 % and 0,5 % of a value in escudos
  and the halves, quarters and 20 % of the fixed fees are exact. Values of facts are `Nat` escudos.
* "por cada 1000$00 ou fracção" is `units v = ⌈v / 1000⌉`. The value-emolument scale (registo predial art. 2 n.º 2,
  registo comercial art. 1 n.º 3, navios art. 1 n.º 3, notariado art. 5 n.º 1) is read as a tranche scale (each band's
  rate on the units inside it): alínea d) says "sobre o excedente", which only fits that reading. The other reading
  (the band's rate on all units, `bandRateFee`) is defined and shown to make the fee fall when the value rises
  (`bandRate_not_monotone`), while the tranche reading is monotone (`tranche_monotone`). The bands overlap at their
  end points ("Até 200000$00" / "De 200000$00 a ..."); under the tranche reading this changes nothing.
* In the registos the scale applies only when the value is "superior a 100000$00", and then "sobre o total do valor":
  read literally, the first 100000$00 is counted too, giving a jump of 1010$00 at the threshold
  (`registry_threshold_jump`). The notarial scale (notariado art. 5) has no threshold (`notary_vs_registry`).
* Commercial art. 2: n.º 2 (quarter) is the specific case of n.º 1 (half) and prevails. Art. 22 reductions and art. 23
  caps: the text does not say whether the cap applies before or after the reduction; both orders are defined and
  shown to differ (`cap_order_matters`). Where an act of CRC art. 3 v) also concerns a cooperative, the 80 % reduction
  is applied alone (no cumulation is stated). The exemption of public enterprises (art. 22 n.º 4) depends on DL 77/79
  art. 5, not read here, so it is a `Bool` input.
* The urgency fee (1 % of value, minimum 7000$00) needs a value; the floor binds exactly below 700000$00.
* Registo civil art. 16 n.º 2: the art. 14 emoluments go wholly to the conservador (or substitute) when they preside
  and draw up the act, or 2/3 to them and 1/3 to the oficial when the oficial assists and draws up. Other
  configurations are not covered by the text (`none`). The proportional split by salary (n.º 3 of civil art. 16, n.º 4
  of the requerimento articles) is floor-rounded, and the monthly cap fixed by ministerial despacho is a parameter;
  what happens to the excess over the cap is not said.
* Registo civil art. 11 n.º 7: "por cada período de duas horas" is read as each period begun (ceiling).
* Notariado art. 4 n.º 3 b) and art. 6 use "por cada hora a mais ou fracção" / value bands as written.
  Notariado art. 16 n.º 2 cross-refers to n.os 3 and 4 of the preceding article (not in this batch, not modelled).
  Times of day are minutes after midnight; "antes das 8 ou depois das 21 horas" is strict on both ends.
* Notariado art. 1 n.º 2 i) ("conforme o que produzir maior emolumento") equals taking the larger value, because
  the notarial scale is monotone (`notary_i_max_value`).
* Vigor 1900-01-01 on most rows is the DB's placeholder date.

## Findings
None. The threshold jump, the cap/reduction order and the unaddressed configurations of civil art. 16 n.º 2 are
noted above as properties, not errors.

## Left out
Registo civil art. 11 n.º 4 (purpose statement on the certificate, a `Bool` validity input only); the meaning of the
acts named in CRC art. 3 v), RNPC regime arts. 6-10 and DL 77/79 art. 5 (inputs).
-/

namespace Law.Acts.Portaria_996_1998.P013

/-- `n` escudos as `Nat`. -/
def esc (n : Nat) : Nat := n * 10000

/-- `⌈a / b⌉` for `b > 0`. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-! ## The value scale shared by the registos and the notariado -/

/-- Units of "1000$00 ou fracção" in a value of `v` escudos. -/
def units (v : Nat) : Nat := ceilDiv v 1000

/-- Tranche reading of the scale a) 10$00 up to 200000$00, b) 5$00 to 1000000$00, c) 4$00 to 10000000$00,
d) 3$00 on the excess, applied to `n` units; result in escudos. -/
def trancheEsc (n : Nat) : Nat :=
  10 * min n 200 + 5 * (min n 1000 - 200) + 4 * (min n 10000 - 1000) + 3 * (n - 10000)

/-- The alternative reading: the rate of the band the value falls in, applied to every unit (d) keeps
"sobre o excedente"); result in escudos. -/
def bandRateEsc (n : Nat) : Nat :=
  if n ≤ 200 then 10 * n else if n ≤ 1000 then 5 * n else if n ≤ 10000 then 4 * n
  else 40000 + 3 * (n - 10000)

/-- Source: Portaria 996/1998 [anexo] art. 2 n.º 2 (vigor 1900-01-01), registo predial table: value emolument,
due only on inscriptions of determined value above 100000$00, on the total value. -/
def registryValueFee (v : Nat) : Nat :=
  if v ≤ 100000 then 0 else esc (trancheEsc (units v))

/-- The registry value emolument under the band-rate reading. -/
def bandRateFee (v : Nat) : Nat :=
  if v ≤ 100000 then 0 else esc (bandRateEsc (units v))

theorem units_mono {v w : Nat} (h : v ≤ w) : units v ≤ units w := by
  unfold units ceilDiv; exact Nat.div_le_div_right (by omega)

theorem trancheEsc_mono {n m : Nat} (h : n ≤ m) : trancheEsc n ≤ trancheEsc m := by
  unfold trancheEsc; omega

/-- Under the tranche reading the registry value emolument never falls when the value rises. -/
theorem tranche_monotone {v w : Nat} (h : v ≤ w) : registryValueFee v ≤ registryValueFee w := by
  unfold registryValueFee esc
  have := trancheEsc_mono (units_mono h)
  split <;> split <;> omega

/-- Under the band-rate reading a higher value pays less: 200000$00 pays 2000$00, 201000$00 pays 1005$00. -/
theorem bandRate_not_monotone :
    bandRateFee 200000 = esc 2000 ∧ bandRateFee 201000 = esc 1005 := by decide +kernel

/-- The two readings coincide inside band a) and differ from band b) on. -/
theorem readings_agree_band_a (v : Nat) (h : v ≤ 200000) : bandRateFee v = registryValueFee v := by
  unfold bandRateFee registryValueFee bandRateEsc trancheEsc
  have : units v ≤ 200 := by unfold units ceilDiv; omega
  split
  · rfl
  · simp only [esc]; omega

/-- "superior a 100000$00 ... sobre o total do valor": one escudo above the threshold adds 1010$00. -/
theorem registry_threshold_jump :
    registryValueFee 100000 = 0 ∧ registryValueFee 100001 = esc 1010 := by decide +kernel

/-! ## Registo predial -/

namespace Predial

/-- Source: Portaria 996/1998 [anexo] art. 2 n.º 1 n.º 3 n.º 4 (vigor 1900-01-01), registo predial table:
inscription fee 3500$00 (doubled for an alteration of the horizontal-property title of indeterminate value), plus
the value emolument unless it is an acquisition inscription prior to the applicant's own. -/
def inscriptionFee (value : Option Nat) (horizontalPropertyAlteration priorAcquisition : Bool) : Nat :=
  match value with
  | none => if horizontalPropertyAlteration then esc 7000 else esc 3500
  | some v => esc 3500 + (if priorAcquisition then 0 else registryValueFee v)

/-- Source: Portaria 996/1998 [anexo] art. 8 (vigor 1900-01-01), registo predial table: urgency fee, 1 % of the
value of the registered fact, at least 7000$00. -/
def urgencyFee (value : Nat) : Nat := max (value * 100) (esc 7000)

/-- The 7000$00 floor binds exactly for facts worth less than 700000$00. -/
theorem urgency_floor_binds (v : Nat) : urgencyFee v = esc 7000 ↔ v ≤ 700000 := by
  unfold urgencyFee esc; omega

/-- Source: Portaria 996/1998 [anexo] art. 10 n.º 1 n.º 2 n.º 4 (vigor 1900-01-01), registo predial table:
certificate or photocopy, 1000$00 up to five pages and 200$00 per extra page; halved for a confirmation. -/
def certificateFee (pages : Nat) (confirmation : Bool) : Nat :=
  let full := esc 1000 + esc 200 * (pages - 5)
  if confirmation then full / 2 else full

/-- Source: Portaria 996/1998 [anexo] art. 10 n.º 3 n.º 4 (vigor 1900-01-01), registo predial table: property
registration title 600$00; halved for its updating. -/
def titleFee (updating : Bool) : Nat := if updating then esc 300 else esc 600

end Predial

/-! ## Requerimento and processo pré-registral (same text in predial art. 16, comercial art. 20, navios art. 16) -/

/-- What the request is for. -/
inductive RequestPurpose where
  | registration (acts : Nat)  -- acts of registration requested (at least one)
  | certificate
  | otherOffice
  deriving Repr

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 1 (vigor 1900-01-01), registo predial and registo de navios
tables; same text in [anexo] art. 20 n.º 1 (vigor 1900-01-01), registo comercial table: request fee 750$00 plus
250$00 per act beyond the first; 250$00 for a certificate; 750$00 for other offices. -/
def requestFee : RequestPurpose → Nat
  | .registration n => esc 750 + esc 250 * (n - 1)
  | .certificate => esc 250
  | .otherOffice => esc 750

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 2 n.º 3 (vigor 1900-01-01), registo predial and navios tables;
[anexo] art. 20 n.º 2 n.º 3 (vigor 1900-01-01), registo comercial table: study of the pre-registration process
1200$00, plus 2500$00 (up to two acts) or 6000$00 (three or more) if the study goes beyond viability; 2500$00 for
an amendment diligence that adds documents without a new request or a ground for refusal. -/
def processFee (acts : Nat) (beyondViability : Bool) (amendment : Bool) : Nat :=
  esc 1200 + (if beyondViability then (if acts ≤ 2 then esc 2500 else esc 6000) else 0)
    + (if amendment then esc 2500 else 0)

/-- The third act more than doubles the study supplement (2500$00 to 6000$00). -/
theorem study_step : processFee 3 true false - processFee 2 true false = esc 3500 := by decide +kernel

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 4 n.º 5 (vigor 1900-01-01), registo predial and navios
tables; [anexo] art. 20 n.º 4 n.º 5 (vigor 1900-01-01), registo comercial table: personal emoluments split by
category salary, each official's monthly amount capped by despacho (`monthlyCap`, a parameter). -/
def personalShare (pool salary totalSalaries monthlyCap : Nat) : Nat :=
  min monthlyCap (pool * salary / totalSalaries)

/-! ## Registo comercial -/

namespace Comercial

/-- Source: Portaria 996/1998 [anexo] art. 1 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 1999-08-25), registo comercial table:
inscription 4500$00 (initial) or 3500$00 (other, and any registration by deposit of documents), plus the value
emolument (`valuePart`, after art. 2) except for deposits. -/
def inscriptionFee (initial deposit : Bool) (valuePart : Nat) : Nat :=
  if deposit then esc 3500 else (if initial then esc 4500 else esc 3500) + valuePart

/-- The content of an alteration of the contract or constitutive act. -/
structure Alteration where
  capitalIncrease : Bool
  firm : Bool              -- a) modificação da firma
  seatOtherArea : Bool     -- b) seat moved to another conservatória's area
  lossCoverReduction : Bool -- c) capital reduction to cover losses
  otherChanges : Bool

/-- Art. 2 n.º 2: the alteration consists only of a), b), c), alone or together. -/
def Alteration.onlyN2 (a : Alteration) : Bool :=
  !a.capitalIncrease && !a.otherChanges && (a.firm || a.seatOtherArea || a.lossCoverReduction)

/-- Source: Portaria 996/1998 [anexo] art. 2 n.º 1 n.º 2 (vigor 1900-01-01), registo comercial table: the value
emolument is quartered for alterations consisting only of firm, seat-area or loss-cover capital reduction, halved for
other modifications without capital increase; `none` is an inscription that is no modification. -/
def valuePart (v : Nat) : Option Alteration → Nat
  | none => registryValueFee v
  | some a =>
    if a.onlyN2 then registryValueFee v / 4
    else if !a.capitalIncrease then registryValueFee v / 2
    else registryValueFee v

theorem quarter_le_half_le_full (v : Nat) :
    registryValueFee v / 4 ≤ registryValueFee v / 2 ∧ registryValueFee v / 2 ≤ registryValueFee v := by
  omega

/-- Source: Portaria 996/1998 [anexo] art. 8 n.º 1 n.º 2 (vigor 1900-01-01), registo comercial table: urgency fee
1 % of the value, at least 7000$00, not due on the averbamento of a voluntary seat change to another area. -/
def urgencyFee (value : Nat) (voluntarySeatChangeOtherArea : Bool) : Nat :=
  if voluntarySeatChangeOtherArea then 0 else max (value * 100) (esc 7000)

/-- Source: Portaria 996/1998 [anexo] art. 10 (vigor 1900-01-01), registo comercial table: certificate or
photocopy 1000$00 up to five pages, 200$00 per extra page, halved for a confirmation. -/
def certificateFee (pages : Nat) (confirmation : Bool) : Nat :=
  let full := esc 1000 + esc 200 * (pages - 5)
  if confirmation then full / 2 else full

/-- Category of a commercial registration act for art. 22 and art. 23. -/
structure Act where
  crc3v : Bool          -- act of CRC art. 3 v)
  n2Alteration : Bool   -- act of art. 2 n.º 2 of the table
  value : Nat
  cooperative : Bool
  publicUtility : Bool
  publicEnterpriseExempt : Bool  -- exemption kept by DL 77/79 art. 5 (input)

/-- Source: Portaria 996/1998 [anexo] art. 22 (vigor 1900-01-01), registo comercial table: exempt for public
utility entities and exempt public enterprises; 80 % reduction for acts of CRC art. 3 v); 50 % for cooperatives.
Applied to a fee `f`. -/
def reduce (a : Act) (f : Nat) : Nat :=
  if a.publicUtility || a.publicEnterpriseExempt then 0
  else if a.crc3v then f / 5
  else if a.cooperative then f / 2
  else f

/-- Source: Portaria 996/1998 [anexo] art. 23 (vigor 1900-01-01), registo comercial table: cap per act, 50000$00
for CRC art. 3 v); for art. 2 n.º 2 acts 300000$00 / 500000$00 / 1000000$00 by value bands at 1000000000$00 and
10000000000$00; 15000000$00 for any other act. -/
def cap (a : Act) : Nat :=
  if a.crc3v then esc 50000
  else if a.n2Alteration then
    (if a.value ≤ 1000000000 then esc 300000
     else if a.value ≤ 10000000000 then esc 500000 else esc 1000000)
  else esc 15000000

/-- Reading 1: reduce, then cap. -/
def feeReduceThenCap (a : Act) (f : Nat) : Nat := min (cap a) (reduce a f)
/-- Reading 2: cap, then reduce. -/
def feeCapThenReduce (a : Act) (f : Nat) : Nat := reduce a (min (cap a) f)

/-- For a CRC art. 3 v) act with a gross fee of 500000$00 the two orders give 50000$00 and 10000$00. -/
theorem cap_order_matters :
    let a : Act := ⟨true, false, 0, false, false, false⟩
    feeReduceThenCap a (esc 500000) = esc 50000 ∧ feeCapThenReduce a (esc 500000) = esc 10000 := by decide +kernel

/-- Cap-then-reduce never exceeds reduce-then-cap. -/
theorem capThenReduce_le (a : Act) (f : Nat) : feeCapThenReduce a f ≤ feeReduceThenCap a f := by
  unfold feeCapThenReduce feeReduceThenCap reduce
  split
  · omega
  · split
    · have : min (cap a) f / 5 ≤ cap a := Nat.le_trans (Nat.div_le_self _ _) (Nat.min_le_left _ _)
      have : min (cap a) f / 5 ≤ f / 5 := Nat.div_le_div_right (Nat.min_le_right _ _)
      omega
    · split
      · have : min (cap a) f / 2 ≤ cap a := Nat.le_trans (Nat.div_le_self _ _) (Nat.min_le_left _ _)
        have : min (cap a) f / 2 ≤ f / 2 := Nat.div_le_div_right (Nat.min_le_right _ _)
        omega
      · omega

/-- The art. 2 n.º 2 cap binds already at 1000000000$00: the quartered value emolument alone exceeds 300000$00. -/
theorem n2_cap_binds : registryValueFee 1000000000 / 4 > esc 300000 := by decide +kernel

end Comercial

/-! ## Registo de navios -/

namespace Navios

/-- Source: Portaria 996/1998 [anexo] art. 1 (vigor 1900-01-01), registo de navios table: inscription 4600$00
(initial) or 3500$00 (other), plus the value emolument on determined values above 100000$00. -/
def inscriptionFee (initial : Bool) (value : Option Nat) : Nat :=
  (if initial then esc 4600 else esc 3500) + (match value with | none => 0 | some v => registryValueFee v)

/-- The initial ship inscription costs 100$00 more than the initial commercial one. -/
theorem navios_vs_comercial_initial :
    inscriptionFee true none = Comercial.inscriptionFee true false 0 + esc 100 := by decide +kernel

/-- Source: Portaria 996/1998 [anexo] art. 7 (vigor 1900-01-01), registo de navios table: urgency fee 1 % of the
value, at least 7000$00, not due on the averbamento of a change of capitania or delegação marítima to another area. -/
def urgencyFee (value : Nat) (capitaniaChangeOtherArea : Bool) : Nat :=
  if capitaniaChangeOtherArea then 0 else max (value * 100) (esc 7000)

/-- Source: Portaria 996/1998 [anexo] art. 10 (vigor 1900-01-01), registo de navios table: certificate or
photocopy 1000$00 up to five pages, 200$00 per extra page, halved for a confirmation. -/
def certificateFee (pages : Nat) (confirmation : Bool) : Nat :=
  let full := esc 1000 + esc 200 * (pages - 5)
  if confirmation then full / 2 else full

end Navios

/-! ## Registo Nacional de Pessoas Colectivas -/

namespace RNPC

/-- Source: Portaria 996/1998 [anexo] art. 3 n.º 1 n.º 2 (vigor 1900-01-01), RNPC table: inscription 2000$00; for
the constitution of a profit-making entity add 0,5 % of the capital, at least 6000$00 and at most 10000000$00. -/
def constitutionFee (profitMaking : Bool) (capital : Nat) : Nat :=
  esc 2000 + (if profitMaking then min (esc 10000000) (max (capital * 50) (esc 6000)) else 0)

/-- Source: Portaria 996/1998 [anexo] art. 3 n.º 1 n.º 3 (vigor 1900-01-01), RNPC table: for a capital increase
of a profit-making entity add 0,5 % of the increase, at most 10000000$00 (no minimum). -/
def increaseFee (profitMaking : Bool) (increase : Nat) : Nat :=
  esc 2000 + (if profitMaking then min (esc 10000000) (increase * 50) else 0)

/-- The 6000$00 floor binds exactly for capital up to 1200000$00; the 10000000$00 ceiling from 2000000000$00. -/
theorem constitution_bounds (c : Nat) :
    (constitutionFee true c = esc 8000 ↔ c ≤ 1200000) ∧
    (constitutionFee true c = esc 10002000 ↔ 2000000000 ≤ c) := by
  unfold constitutionFee esc; simp only [if_true]; omega

end RNPC

/-! ## Registo civil -/

namespace Civil

/-- Kind of civil-registry certificate. -/
inductive CertKind where
  | registration | negative
  | socialSecurityOrId   -- abono de família, segurança social, nascimento para bilhete de identidade
  | document (pages : Nat)

/-- Source: Portaria 996/1998 [anexo] art. 11 n.º 1 n.º 2 n.º 3 n.º 5 (vigor 1900-01-01), registo civil table:
certificate 1000$00, negative certificate 1200$00, 500$00 for social security or identity-card purposes, document
certificate 1000$00 plus 200$00 per page. -/
def certificateFee : CertKind → Nat
  | .registration => esc 1000
  | .negative => esc 1200
  | .socialSecurityOrId => esc 500
  | .document p => esc 1000 + esc 200 * p

/-- Source: Portaria 996/1998 [anexo] art. 11 n.º 4 (vigor 1900-01-01), registo civil table: a reduced-fee
certificate may be used only for the purpose it states. -/
def reducedCertUsable (statedPurpose usedFor : Nat) : Bool := statedPurpose == usedFor

/-- Source: Portaria 996/1998 [anexo] art. 11 n.º 6 n.º 7 (vigor 1900-01-01), registo civil table: requisition of
a certificate from another conservatória 250$00; genealogical consultation 1000$00 per two-hour period begun. -/
def requisitionFee : Nat := esc 250
def genealogyFee (minutes : Nat) : Nat := esc 1000 * ceilDiv minutes 120

/-- Who presided over and who drew up an art. 14 act. -/
inductive Art14Config where
  | conservadorPresidesAndDraws
  | conservadorPresidesOficialAssistsAndDraws
  | other

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 1 n.º 2 (vigor 1900-01-01), registo civil table: thirds of an
art. 14 emolument going to (conservador or substitute, oficial); `none` where the text gives no split. -/
def art14Thirds : Art14Config → Option (Nat × Nat)
  | .conservadorPresidesAndDraws => some (3, 0)
  | .conservadorPresidesOficialAssistsAndDraws => some (2, 1)
  | .other => none

theorem art14_thirds_sum (c : Art14Config) (p : Nat × Nat) (h : art14Thirds c = some p) : p.1 + p.2 = 3 := by
  cases c <;> simp [art14Thirds] at h <;> subst h <;> rfl

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 3 n.º 4 (vigor 1900-01-01), registo civil table: the
emoluments of arts. 10 n.º 1, 11 n.º 6, 13 n.º 2 and 15 shared by salary, capped monthly by despacho. -/
def personalShareCivil (pool salary totalSalaries monthlyCap : Nat) : Nat :=
  personalShare pool salary totalSalaries monthlyCap

end Civil

/-! ## Notariado -/

namespace Notariado

/-- Basis for the value of a notarial act. -/
inductive ActBasis where
  | general (goods : Nat)
  | permuta (goodsSum cashSupplement : Nat)                 -- a) cash supplement excluded
  | dacao (debts goods : Nat)                               -- b)
  | garantia (capital : Nat)                                -- c)
  | arrendamento (rentTotal : Nat)                          -- d) first sentence
  | periodic (perYear years : Nat) (indeterminate : Bool)   -- d) second sentence
  | locacaoFinanceira (total : Nat)                         -- e)
  | emprestimo (capital : Nat)                              -- f)
  | sociedade (capital : Nat)                               -- g)
  | aumento (increase : Nat)                                -- h)
  | aumentoComAlteracao (increase capitalAfter : Nat)       -- i)
  | aumentoComTransformacao (capitalAfter : Nat)            -- j)
  | reducao (capitalAfter : Nat)                            -- l)
  | fusaoIncorporacao (capital patrimony : Nat)             -- m)
  | fusaoNova (capitalSum patrimonySum : Nat)               -- n)
  | acordoCredores (newCapital : Nat)                       -- o)
  | associacao (entries : Nat)                              -- p)
  | propriedadeHorizontal (fractions : Nat)                 -- q)
  | rectificacao (oldValue newValue : Nat)                  -- r)
  | liquidacao (assets capital : Nat)                       -- s)

/-- Source: Portaria 996/1998 [anexo] art. 5 n.º 1 (vigor 1998-12-03), notariado table: value emolument on acts of
determined value, by 1000$00 or fraction, on the same scale as the registos but with no threshold. -/
def notaryValueFee (v : Nat) : Nat := esc (trancheEsc (units v))

/-- Source: Portaria 996/1998 [anexo] art. 1 (vigor 1900-01-01), notariado table: value of a notarial act; periodic
payments count 20 years when indeterminate or longer; i) takes the basis giving the larger emolument. -/
def actValue : ActBasis → Nat
  | .general g => g
  | .permuta s _ => s
  | .dacao d g => max d g
  | .garantia c | .arrendamento c | .locacaoFinanceira c | .emprestimo c | .sociedade c => c
  | .periodic y n ind => if ind || n > 20 then y * 20 else y * n
  | .aumento i => i
  | .aumentoComAlteracao i c => if notaryValueFee c ≤ notaryValueFee i then i else c
  | .aumentoComTransformacao c | .reducao c | .acordoCredores c | .associacao c | .propriedadeHorizontal c => c
  | .fusaoIncorporacao c p | .fusaoNova c p => max c p
  | .rectificacao o n => n - o
  | .liquidacao a c => max a c

/-- i) "o que produzir maior emolumento" always yields the larger emolument of the two. -/
theorem notary_i_max_value (i c : Nat) :
    notaryValueFee (actValue (.aumentoComAlteracao i c)) = max (notaryValueFee i) (notaryValueFee c) := by
  simp only [actValue]; split <;> omega

theorem notaryValueFee_mono {v w : Nat} (h : v ≤ w) : notaryValueFee v ≤ notaryValueFee w := by
  unfold notaryValueFee esc; have := trancheEsc_mono (units_mono h); omega

/-- The notarial scale equals the registry one above 100000$00 and is positive below where the registry's is 0. -/
theorem notary_vs_registry (v : Nat) :
    (100000 < v → notaryValueFee v = registryValueFee v) ∧
    (0 < v → v ≤ 100000 → 0 < notaryValueFee v ∧ registryValueFee v = 0) := by
  unfold notaryValueFee registryValueFee
  refine ⟨fun h => by rw [if_neg (by omega)], fun h1 h2 => ⟨?_, by rw [if_pos h2]⟩⟩
  have : 1 ≤ units v := by unfold units ceilDiv; omega
  unfold esc trancheEsc; omega

/-- Kind of instrument for art. 4. -/
inductive Instrument where
  | escritura
  | testamento
  | acta (minutes : Nat)
  | avulso
  deriving Repr

/-- Source: Portaria 996/1998 [anexo] art. 4 (vigor 1900-01-01), notariado table: escritura with one act 10000$00;
public or international will, approval or opening of a sealed will 5000$00; minutes of a meeting 10000$00 for the
first hour plus 3000$00 per further hour or fraction; other instruments (except protests) 5000$00. -/
def baseFee : Instrument → Nat
  | .escritura => esc 10000
  | .testamento => esc 5000
  | .acta m => esc 10000 + esc 3000 * ceilDiv (m - 60) 60
  | .avulso => esc 5000

/-- Source: Portaria 996/1998 [anexo] art. 5 n.º 2 (vigor 1998-12-03), notariado table: in partilhas and doações
5000$00 per good described, at most 150000$00. -/
def goodsFee (goods : Nat) : Nat := min (esc 150000) (esc 5000 * goods)

/-- The goods supplement stops growing at the 30th good. -/
theorem goods_cap (g : Nat) : goodsFee g = esc 150000 ↔ 30 ≤ g := by unfold goodsFee esc; omega

/-- Source: Portaria 996/1998 [anexo] art. 4 art. 5 (vigor 1998-12-03), notariado table: escritura or instrument
fee: base, plus the value emolument if the value is determined, plus the goods supplement for partilha or doação. -/
def instrumentFee (i : Instrument) (value : Option Nat) (partilhaOuDoacao : Bool) (goods : Nat) : Nat :=
  baseFee i + (match value with | none => 0 | some v => notaryValueFee v)
    + (if partilhaOuDoacao then goodsFee goods else 0)

/-- Source: Portaria 996/1998 [anexo] art. 6 (vigor 1900-01-01), notariado table: protest of a credit instrument
500$00 up to 100000$00, 1000$00 up to 1000000$00, 1500$00 above. -/
def protestFee (titleValue : Nat) : Nat :=
  if titleValue ≤ 100000 then esc 500 else if titleValue ≤ 1000000 then esc 1000 else esc 1500

/-- Source: Portaria 996/1998 [anexo] art. 6 n.º 2 n.º 3 (vigor 1900-01-01), notariado table: withdrawal of a title
before protest 500$00; written information on a protest record 1000$00 per title. -/
def withdrawalFee : Nat := esc 500
def protestInfoFee (titles : Nat) : Nat := esc 1000 * titles

/-- Source: Portaria 996/1998 [anexo] art. 8 (vigor 1999-08-25), notariado table: certificate, photocopy, other
certificate, pública-forma, conferência or extract 1000$00 up to eight pages, 200$00 per page from the 9th;
unauthenticated simple photocopy 100$00 per page or fraction. -/
def certificateFee (pages : Nat) : Nat := esc 1000 + esc 200 * (pages - 8)
def simplePhotocopyFee (pages : Nat) : Nat := esc 100 * pages

/-- A six-page certificate costs 1000$00 at the notary but 1200$00 at the land, commercial or ship registry. -/
theorem six_pages : certificateFee 6 = esc 1000 ∧ Predial.certificateFee 6 false = esc 1200 ∧
    Comercial.certificateFee 6 false = esc 1200 ∧ Navios.certificateFee 6 false = esc 1200 := by decide +kernel

/-- Source: Portaria 996/1998 [anexo] art. 16 n.º 1 n.º 3 (vigor 1900-01-01), notariado table: act outside regular
hours at the parties' request 7500$00, doubled before 8:00, after 21:00 or on a day the office is closed.
`startMinute` is minutes after midnight. -/
def offHoursFee (outsideRegularHours : Bool) (startMinute : Nat) (officeClosed : Bool) : Nat :=
  if !outsideRegularHours then 0
  else if startMinute < 480 || startMinute > 1260 || officeClosed then esc 15000 else esc 7500

theorem offHours_boundary : offHoursFee true 1260 false = esc 7500 ∧ offHoursFee true 1261 false = esc 15000 := by
  decide +kernel

end Notariado

end Law.Acts.Portaria_996_1998.P013
