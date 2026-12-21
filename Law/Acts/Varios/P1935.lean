import Law.Common

/-!
# Miscellaneous portarias, part 1935

## Articles formalized
* Portaria 178-B/2016 (tarifa social de eletricidade): decreto art. 8 (monthly data-exchange deadlines),
  art. 10 (n.º 1 scope and 31-12-2016 deadline for supplier information; n.º 3 address presumption).
* Portaria 298/2017 (taxas DGAV, materiais de propagação): decreto art. 3 (annual CPI update and rounding),
  art. 5 (entry into force and transitional scope); anexo art. 1 (plantas ornamentais), art. 2 (materiais
  vitícolas), art. 3 (hortícolas e frutícolas), art. 5 (nemátodo da madeira do pinheiro): the rules around the
  missing tables (minimum fee, reductions, dispensations, fixed amounts, revenue splits, supervision at 10 %).
* Portaria 337-C/2018 (comparticipação de tratamentos termais): art. 3 (35 % capped at € 95, 12-21 days, one per
  user, SNS primary-care prescription), art. 4 (30-day prescription validity, eligible providers), art. 6 (45/90-day
  IT deadlines).
* Portaria 138-D/2021 (portagens): art. 2 (50 % reduction), art. 5 (modulation discounts for freight/passenger
  vehicles: periods, motorway groups, eligibility, fee cap, 15-day decision, validity), art. 7 (transitional rule).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Rate`, 1 % = 1000). Percentages are kept exact in scaled units
  (`Cents × Rate`, 10⁻⁵ cent) unless the article fixes a rounding; Portaria 337-C/2018 art. 3 is floored to the cent.
* The fee tables of Portaria 298/2017 are "ver documento original": the table amounts are inputs; only the rules the
  articles state around them are encoded.
* Portaria 298/2017 art. 3: "arredondamento para a casa decimal" read as rounding to € 0,10, half-up (the method is
  not stated); fees below € 1,00 are rounded to the cent. The "< € 1,00" test is applied to the updated unrounded value.
* Portaria 298/2017 art. 5: "30 dias após a sua publicação" counted from the day after publication (2017-10-12), which
  gives 2017-11-11, the vigor date the DB shows for the annex articles (`entradaVigor_coincide_vigor_anexo`).
* Portaria 138-D/2021 art. 5: the day is split by minute of the day at the end of the aggregated transaction (n.º 3);
  "dia útil" and "sábado, domingo ou feriado nacional" are separate inputs.
* Judgement facts (prescription by SNS primary care, authenticity of documents, de minimis threshold reached, licence
  status of a spa) are `Bool` inputs.

## Notes (not findings)
* Portaria 138-D/2021 art. 5 n.º 1: a weekday that is not a "dia útil" but is not a national holiday either (e.g. a
  municipal holiday) between 08:00 and 19:59 falls in neither period (`modulacao_lacuna_feriado_local`); depends on
  whether such a day counts as "dia útil".
* Portaria 138-D/2021 art. 5: motorways of group C (A 4 Sendim-Águas Santas, A 17, A 25 Aveiro-Albergaria, A 28, A 29,
  A 41, A 42) get a discount only at night; in every group the night discount is at least the day one
  (`desconto_noturno_ge_diurno`).
* Portaria 298/2017 art. 3: rounding to € 0,10 can lower a fee whose base has cents even with positive inflation
  (`atualizacao_pode_descer`); the base table values are not in the DB, so this is a note.
* Portaria 298/2017 art. 5: "processos iniciados após essa data" leaves a process started on 2017-11-11 itself under
  the old regime (strict reading).
* Portaria 337-C/2018 art. 3: the € 95 cap binds from a price of € 271,43 (`comparticipacao_teto_desde`).

## Findings
* Portaria 298/2017 [anexo] art. 1 n.º 4 / n.º 5 b) (depends on the reading; same pattern in art. 3
  n.º 8 / n.º 9 b)): the € 30 minimum is due «sempre que o somatório dos valores das taxas previstas
  nos n.os 3, 4 e 5 da tabela, que lhes seriam aplicáveis ... seja inferior a este valor», while
  n.º 5 b) dispenses small suppliers of «o pagamento das taxas previstas nos n.os 3, 4 e 5». If the
  dispensation covers only those fees and not the minimum, a small supplier with € 20 of such fees
  pays € 30 and one with € 40 pays nothing (`minimo_literal_nao_monotono`). If it also covers the
  minimum, which stands in for the same fees, the small supplier pays nothing in both cases and the
  defect disappears. `inspecaoLiteral` encodes the first reading and `inspecaoDispensaTotal` the
  second; no rule of the portaria says which one holds.

## Left out
The contents of the missing fee tables; the competence rules (who liquidates/collects) except where they fix a revenue
split; protocols and IT obligations of Portaria 178-B/2016 art. 10 n.os 2 and 4; the rounding of tolls "nos termos da
legislação em vigor".
-/

namespace Law.Acts.Varios.P1935

open Law

/-! ## Portaria 178-B/2016 -/

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Last day of the month before (y, m), for m in 1..12. -/
def prevMonthEnd (y m : Nat) : Date :=
  if m = 1 then ⟨y - 1, 12, 31⟩ else ⟨y, m - 1, Date.daysInMonth y (m - 1)⟩

/-- Add `n` working days after `d` (the sending day excluded), with an explicit fuel bound. -/
def addWorkingDaysAux (isWD : Date → Bool) : Nat → Date → Nat → Date
  | 0, d, _ => d
  | _ + 1, d, 0 => d
  | f + 1, d, n + 1 =>
    let d' := d.addDays 1
    if isWD d' then addWorkingDaysAux isWD f d' n else addWorkingDaysAux isWD f d' (n + 1)

def addWorkingDays (isWD : Date → Bool) (d : Date) (n : Nat) : Date :=
  addWorkingDaysAux isWD (n * 10 + 60) d n

/-- Source: Portaria 178-B/2016 [decreto] art. 8 (vigor 2021-03-01). Monthly cycle for month (y, m): a) ORD → OLMC by
the last day of the previous month; b) OLMC → DGEG by the 5th day of the month; c) OLMC → ORD within two working days
after DGEG sends the information. -/
structure CicloMensal where
  prazoORD : Date
  prazoOLMCparaDGEG : Date
  prazoOLMCparaORD : Date

def cicloMensal (isWD : Date → Bool) (y m : Nat) (envioDGEG : Date) : CicloMensal :=
  { prazoORD := prevMonthEnd y m
    prazoOLMCparaDGEG := ⟨y, m, 5⟩
    prazoOLMCparaORD := addWorkingDays isWD envioDGEG 2 }

/-- The ORD deadline always precedes the OLMC → DGEG deadline (any year ≥ 1, any month). -/
theorem prazoORD_antes_OLMC (isWD : Date → Bool) (y m : Nat) (e : Date) (hy : 1 ≤ y) (hm1 : 1 ≤ m) (hm2 : m ≤ 12) :
    (cicloMensal isWD y m e).prazoORD < (cicloMensal isWD y m e).prazoOLMCparaDGEG := by
  have h := daysInMonth_le_31 y (m - 1)
  show Date.key _ < Date.key _
  simp only [cicloMensal, prevMonthEnd]
  split <;> simp only [Date.key] <;> omega

/-- Source: Portaria 178-B/2016 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Suppliers must inform BTN clients with
contracted power ≤ 6,9 kVA (power in tenths of kVA) by 31-12-2016; `true` = communication on time or not owed. -/
def informacaoCumprida (btn : Bool) (potenciaDecimosKVA : Nat) (comunicadoEm : Option Date) : Bool :=
  if btn && potenciaDecimosKVA ≤ 69 then
    match comunicadoEm with
    | some d => decide (d ≤ (⟨2016, 12, 31⟩ : Date))
    | none => false
  else true

/-- Source: Portaria 178-B/2016 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The address given by social security or AT is
presumed to be the permanent home (rebuttable presumption); otherwise it must be shown. -/
def habitacaoPermanente (moradaDeSSouAT rebatida provada : Bool) : Bool :=
  if moradaDeSSouAT then !rebatida else provada

/-! ## Portaria 298/2017 -/

/-- Source: Portaria 298/2017 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Annual update from 2018 (on 1 March) by the
CPI coefficient (`coef` in milli-percent, 100000 = 1): fees ≥ € 1,00 rounded to € 0,10, fees below rounded to the cent
(half-up). -/
def taxaAtualizada (taxa : Cents) (coef : Rate) : Cents :=
  let exact := taxa * coef            -- units of 10⁻⁵ cent
  if exact < 100 * 100000 then (exact + 50000) / 100000
  else ((exact + 500000) / 1000000) * 10

/-- Source: Portaria 298/2017 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The update applies from 1 March of each year
from 2018. -/
def atualizacaoAplicavel (d : Date) : Bool := d.y ≥ 2018 && decide (d ≥ (⟨d.y, 3, 1⟩ : Date))

/-- Rounding to € 0,10 can lower a fee with cents despite 0,1 % inflation: € 1,04 → € 1,00. -/
theorem atualizacao_pode_descer : taxaAtualizada 104 100100 = 100 := by decide

/-- Publication date of Portaria 298/2017 (header of the DB entry). -/
def publicacao298 : Date := ⟨2017, 10, 12⟩

/-- Source: Portaria 298/2017 [decreto] art. 5 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entradaVigor298 : Date := publicacao298.addDays 30

theorem entradaVigor_coincide_vigor_anexo : entradaVigor298 = ⟨2017, 11, 11⟩ := by decide +kernel

/-- Source: Portaria 298/2017 [decreto] art. 5 (vigor 1900-01-01). The new fees apply to processes started after entry
into force; for CNV / vine-clone fees (art. 2 table I) also to pending processes not yet liquidated. -/
def novoRegimeAplica (inicio : Date) (cnvOuClone liquidado : Bool) : Bool :=
  decide (inicio > entradaVigor298) || (cnvOuClone && !liquidado)

/-- Revenue split in scaled units: share `r` (milli-percent) of `x`. -/
def quota (x : Cents) (r : Rate) : Int := scaled x r

/-- Source: Portaria 298/2017 [anexo] art. 1 n.º 4 (vigor 2017-11-11). Minimum annual fee of € 30 when the sum of
the fees of n.os 3-5 is below € 30. -/
def minimoAnual (soma : Cents) : Cents := if soma < 3000 then 3000 else soma

/-- Source: Portaria 298/2017 [anexo] art. 1 n.º 5 (vigor 2017-11-11). Literal combination of n.º 4 and n.º 5 b):
the minimum is tested on the fees that "would be" applicable; small suppliers (art. 7 n.º 4 DL 237/2000) are
dispensed of the n.os 3-5 fees but not of the minimum. -/
def inspecaoLiteral (pequeno : Bool) (soma : Cents) : Cents :=
  if soma < 3000 then 3000 else if pequeno then 0 else soma

/-- The other reading: the n.º 5 b) dispensation also covers the minimum. -/
def inspecaoDispensaTotal (pequeno : Bool) (soma : Cents) : Cents :=
  if pequeno then 0 else minimoAnual soma

/-- Finding (depends on the reading): if the dispensation does not cover the minimum, a small
supplier with less activity pays more. If it does, that supplier pays nothing. -/
theorem minimo_literal_nao_monotono :
    inspecaoLiteral true 2000 = 3000 ∧ inspecaoLiteral true 4000 = 0 ∧ inspecaoDispensaTotal true 2000 = 0 := by
  decide

/-- Source: Portaria 298/2017 [anexo] art. 1 n.º 5 a) (vigor 2017-11-11). Small suppliers: 50 % of the table n.os 1-2
fees; if they also request the point-1 licences of tables II of arts. 2/3, € 100 for all (renewals € 60). Also n.º 7:
50 % reduction for organic-only producers. Result in scaled units. -/
def licencaOrnamentais (taxaTabela : Cents) (pequeno simultaneo renovacao biologico : Bool) : Int :=
  if pequeno && simultaneo then (if renovacao then 6000 else 10000) * 100000
  else
    let r1 : Rate := if pequeno then 50000 else 100000
    let r2 : Rate := if biologico then 50000 else 100000
    taxaTabela * r1 * r2 / 100000

/-- Source: Portaria 298/2017 [anexo] art. 1 n.º 10 (vigor 2017-11-11). A holder of several of the point-1 licences
(art. 1, art. 2 table II, art. 3 table II) pays one renewal fee of € 80 for all (€ 60 for small suppliers under n.º 5
a)); otherwise the sum of the individual renewals. Also n.º 6: € 44 per import opinion. -/
def renovacaoConjunta (renovacoes : List Cents) (pequeno : Bool) : Cents :=
  if renovacoes.length ≥ 2 then (if pequeno then 6000 else 8000) else renovacoes.foldl (· + ·) 0

def taxaParecerImportacao (n : Nat) : Cents := 4400 * n

/-- Source: Portaria 298/2017 [anexo] art. 1 n.º 2 (vigor 2017-11-11). Renewal fees (and, by n.º 3, the n.os 3-5 fees)
are split 25 % DGAV / 75 % DRAP. -/
def repartoOrnamentais (x : Cents) : Int × Int := (quota x 25000, quota x 75000)

theorem reparto_soma (x : Cents) : (repartoOrnamentais x).1 + (repartoOrnamentais x).2 = x * 100000 := by
  simp only [repartoOrnamentais, quota, scaled]; omega

/-- Source: Portaria 298/2017 [anexo] art. 2 n.º 2 (vigor 2017-11-11). Vine-material fees: table III inspections under
official supervision at 10 %; n.º 7 organic 50 % except table I; n.º 6 € 30 minimum on table III amounts; n.º 5 split
30 % DGAV / 70 % DRAP. `tabela` is 1, 2 or 3. Scaled units. -/
def taxaViticola (tabela : Nat) (valor : Cents) (supervisao biologico : Bool) : Int :=
  let rS : Rate := if tabela = 3 && supervisao then 10000 else 100000
  let rB : Rate := if tabela ≠ 1 && biologico then 50000 else 100000
  valor * rS * rB / 100000

def repartoViticolaIII (x : Cents) : Int × Int := (quota x 30000, quota x 70000)

/-- Source: Portaria 298/2017 [anexo] art. 3 n.º 2 (vigor 2017-11-11). Horticultural / fruit fees: tables III-IV under
supervision at 10 %; n.º 9 small producers 50 % on table II, dispensed of table IV; n.º 11 organic 50 % except table I,
table III n.º 4 and the € 44 opinion; n.º 7 DRAP collections split 25/75 (CAC) or 40/60 (certified). -/
def taxaHorticola (tabela : Nat) (iii4 : Bool) (valor : Cents) (supervisao pequeno biologico : Bool) : Int :=
  if pequeno && tabela = 4 then 0 else
  let rS : Rate := if (tabela = 3 || tabela = 4) && supervisao && !iii4 then 10000 else 100000
  let rP : Rate := if pequeno && tabela = 2 then 50000 else 100000
  let rB : Rate := if biologico && tabela ≠ 1 && !iii4 then 50000 else 100000
  valor * rS * rP * rB / 10000000000

def repartoHorticolaDRAP (x : Cents) (cac : Bool) : Int × Int :=
  if cac then (quota x 25000, quota x 75000) else (quota x 40000, quota x 60000)

/-- Source: Portaria 298/2017 [anexo] art. 3 n.º 13 (vigor 2017-11-11). Withdrawing the RNVF application after the exams
started does not remove the table I fee. -/
def taxaTabelaIDevida (examesIniciados desistiu : Bool) : Bool := examesIniciados || !desistiu

/-- Source: Portaria 298/2017 [anexo] art. 5 n.º 7 (vigor 1900-01-01). Pinewood-nematode fees: table n.º 4 procedures
under supervision by recognised entities at 10 %; n.º 5 DRAP collections split 25 % DGAV / 75 % DRAP. -/
def taxaNematodo (itemN4 supervisaoReconhecida : Bool) (valor : Cents) : Int :=
  if itemN4 && supervisaoReconhecida then valor * 10000 else valor * 100000

def repartoNematodoDRAP (x : Cents) : Int × Int := (quota x 25000, quota x 75000)

/-! ## Portaria 337-C/2018 -/

/-- Source: Portaria 337-C/2018 [decreto] art. 3 (vigor 1900-01-01). 35 % of the price, capped at € 95, if prescribed
by SNS primary care, lasting 12-21 days, and the first co-funded treatment of the user (floored to the cent). -/
def comparticipacao (preco : Cents) (prescricaoCSP : Bool) (dias : Nat) (jaComparticipado : Bool) : Cents :=
  if prescricaoCSP && 12 ≤ dias && dias ≤ 21 && !jaComparticipado then min (preco * 35 / 100) 9500 else 0

theorem comparticipacao_teto_desde (p : Cents) (hp : 27143 ≤ p) : comparticipacao p true 15 false = 9500 := by
  unfold comparticipacao; rw [if_pos (by decide)]; unfold Cents at *; rw [Int.min_def]; split <;> omega

theorem comparticipacao_abaixo_teto (p : Cents) (h0 : 0 ≤ p) (hp : p ≤ 27142) :
    comparticipacao p true 15 false = p * 35 / 100 := by
  unfold comparticipacao; rw [if_pos (by decide)]; unfold Cents at *; rw [Int.min_def]; split <;> omega

/-- Source: Portaria 337-C/2018 [decreto] art. 4 n.º 3 (vigor 2019-04-03). Prescription valid for 30 days; n.º 4
provider must hold a valid ministerial licence or be a pre-existing spa without art. 22 DL 142/2004 changes. -/
def prestacaoValida (prescricao uso : Date) (licenciado preexistenteSemAlteracoes : Bool) : Bool :=
  decide (prescricao ≤ uso) && decide (uso ≤ prescricao.addDays 30) && (licenciado || preexistenteSemAlteracoes)

/-- Source: Portaria 337-C/2018 [decreto] art. 6 (vigor 1900-01-01). SPMS deadlines from entry into force: 45 days for the
clinical software (n.º 1), 90 days for the small-provider platform (n.º 2). -/
def prazosSPMS (entradaVigor : Date) : Date × Date := (entradaVigor.addDays 45, entradaVigor.addDays 90)

/-! ## Portaria 138-D/2021 -/

/-- Source: Portaria 138-D/2021 [decreto] art. 2 (vigor 1900-01-01). Classes 1-4 on the annex I/II stretches of the
DL 67-A/2010 / DL 111/2011 regimes pay 50 % (scaled units, rounding left to other legislation). -/
def portagemReduzida (taxa : Cents) (classe : Nat) (anexoIouII : Bool) : Int :=
  if anexoIouII && 1 ≤ classe && classe ≤ 4 then taxa * 50000 else taxa * 100000

inductive Grupo | A | B | C | outro
  deriving DecidableEq, Repr

inductive Periodo | diurno | noturno | nenhum
  deriving DecidableEq, Repr

/-- Source: Portaria 138-D/2021 [decreto] art. 5 n.º 1 (vigor 2023-12-12). Day: working days 08:00-19:59; night:
working days 20:00-07:59 and weekends / national holidays. Minute of day at the end of the transaction (n.º 3). -/
def periodo (diaUtil fimSemanaOuFeriadoNacional : Bool) (minuto : Nat) : Periodo :=
  if fimSemanaOuFeriadoNacional then .noturno
  else if diaUtil then (if 480 ≤ minuto && minuto ≤ 1199 then .diurno else .noturno)
  else .nenhum

/-- Source: Portaria 138-D/2021 [decreto] art. 5 n.º 1 (vigor 2023-12-12). Discount: group A (A22, A23, A24, A25
Albergaria-Vilar Formoso) 15 % / 40 %; group B (A4 Marão, A4 Vila Real-Bragança, A13 Atalaia-Coimbra Sul, A13-1)
35 % / 55 %; group C (A4 Sendim-Águas Santas, A17, A25 Aveiro-Albergaria, A28, A29, A41, A42) 0 % / 30 %. -/
def desconto : Grupo → Periodo → Rate
  | .A, .diurno => 15000 | .A, .noturno => 40000
  | .B, .diurno => 35000 | .B, .noturno => 55000
  | .C, .noturno => 30000
  | _, _ => 0

theorem desconto_noturno_ge_diurno (g : Grupo) : desconto g .diurno ≤ desconto g .noturno := by
  cases g <;> decide

theorem modulacao_lacuna_feriado_local (m : Nat) : periodo false false m = .nenhum := rfl

/-- Source: Portaria 138-D/2021 [decreto] art. 5 n.os 5-6 (vigor 2023-12-12). Habilitation conditions: proof of
for-hire licence, emissions at least EURO III, and (Portuguese licence) no tax / social-security debt. -/
def habilitavel (licenca : Bool) (classeEuro : Nat) (licencaPT semDividas : Bool) : Bool :=
  licenca && 3 ≤ classeEuro && (!licencaPT || semDividas)

/-- Earliest of a list of dates. -/
def minDate : List Date → Option Date
  | [] => none
  | d :: ds => match minDate ds with
    | none => some d
    | some e => some (if d ≤ e then d else e)

/-- Source: Portaria 138-D/2021 [decreto] art. 5 n.º 9 (vigor 2023-12-12). Discount applies at time `t` to classes 2-4
with an ECP device (n.º 4), from approval (n.º 9) until the earliest document expiry (n.º 11). Returns the rate. -/
def descontoAplicavel (classe : Nat) (ecp : Bool) (deferimento : Date) (validades : List Date) (t : Date)
    (g : Grupo) (p : Periodo) : Rate :=
  match minDate validades with
  | some fim =>
    if 2 ≤ classe && classe ≤ 4 && ecp && decide (deferimento ≤ t) && decide (t ≤ fim) then desconto g p else 0
  | none => 0

/-- Source: Portaria 138-D/2021 [decreto] art. 5 n.º 7 (vigor 2023-12-12). Service fee ≤ € 3,50; n.º 10 decision within
15 days of submission; n.º 8 discounts obtained with non-authentic documents must be repaid. -/
def taxaServicoValida (t : Cents) : Bool := 0 ≤ t && t ≤ 350

def prazoDecisao (submissao : Date) : Date := submissao.addDays 15

def restituicao (autenticos : Bool) (beneficio : Cents) : Cents := if autenticos then 0 else beneficio

/-- Combined art. 2 and art. 5 (n.º 2: the discounts apply to the reduced tolls): group A at night on an annex I/II
stretch pays 30 % of the original toll. -/
theorem combinado_grupoA_noite (x : Cents) :
    portagemReduzida x 2 true * (100000 - desconto .A .noturno) = x * 30000 * 100000 := by
  simp only [portagemReduzida, desconto]; simp; omega

inductive Regime | alargado328A | art4
  deriving DecidableEq, Repr

/-- Source: Portaria 138-D/2021 [decreto] art. 7 (vigor 1900-01-01). n.º 1 users under Portaria 309-B/2020 move
automatically to art. 5; n.os 2-4 the extended benefit of Portaria 328-A/2018 lasts until 31-12-2021 or the de minimis
threshold, prevails over art. 4 while the habilitation is in force, unless the user withdrew. -/
def migraAutomaticamente (beneficiava309B : Bool) : Bool := beneficiava309B

def regimeAplicado (habilitacao328A : Bool) (d : Date) (deMinimisAtingido desistiu : Bool) : Regime :=
  if habilitacao328A && decide (d ≤ (⟨2021, 12, 31⟩ : Date)) && !deMinimisAtingido && !desistiu then .alargado328A
  else .art4

theorem apos_2021_art4 (h : Bool) (d : Date) (dm w : Bool) (hd : 2022 ≤ d.y) : regimeAplicado h d dm w = .art4 := by
  have : ¬ (d ≤ (⟨2021, 12, 31⟩ : Date)) := by
    show ¬ (d.key ≤ Date.key ⟨2021, 12, 31⟩); simp only [Date.key]; omega
  simp [regimeAplicado, this]

end Law.Acts.Varios.P1935
