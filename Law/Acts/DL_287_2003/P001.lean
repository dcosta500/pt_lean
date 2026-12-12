import Law.Common
import Law.Prazos.Counting

/-!
# DL 287/2003: transitional regime of the property tax reform, and CIMI 2, 3, 11, 11-B, 13, 13-A, 25, 26, 52, 54, 62

## Articles formalized
Decree (`decreto`): 13 (valuation elements), 14 (sewer charges), 15 (general valuation), 15-C (documents), 15-F (second
valuation), 15-O (safeguard), 16 (updating of values), 17 (let buildings), 20 (complaints), 23 (tax number), 24
(communication of the municipal rates), 27 (IMT and stamp duty base).
CIMI (`anexo`): 2 (prédio), 3 (rustic), 11 (public bodies), 11-B (housing procedures), 13 (registration), 13-A (jointly
owned property of spouses), 25 (farming costs), 26 (prices), 52 and 54 (JAM), 62 (CNAPU).

## Modelling choices and readings
* Money is in integer cents and rates in milli-percent (the units of `Law.Common`), written `Int`; a result
  kept exact in a smaller unit says so. The law gives no rounding rule here. Facts left to judgment or to another act are `Bool` inputs.
* Periods in days are nominal (last day = trigger + n) and periods in months end on the corresponding day
  (`Law.Prazos.addMonths`). Transfer of an end that falls on a closed day is in `Law.Prazos.Counting`, not here.
* The date of publication (12 November 2003) is that of the Diário da República in the DB title. The CIMI entered into
  force on 1 December 2003 (decree 32 n.º 1).
* Decree 13 n.º 1: the elements had to be approved by 10 May 2004, after the CIMI was in force
  (`elementos_depois_do_CIMI`); spent.
* Decree 14: the "um quarto" limb rests on CIMI 112 n.º 1 b), now "(Revogada.)", so it has no rate to apply to; and n.º 2
  points to CIMI 112 n.º 3, today the tripling for vacant and ruined buildings; the final part of CIMI 112 n.º 8 no longer
  sets a rate. The definitions take the rate as input.
* Decree 15-O n.º 2 and n.º 3: n.º 1 names 2012 and 2013, n.º 2 says only "em cada ano". Both readings are kept
  (`semLimiteDeAnos`); `n2_bienio_salto` gives what the two-year reading costs in 2014.
* Decree 27 n.º 3: the DB shows the original wording. DL 211/2005 (decree, 6) gave it a wider one (stamp duty and
  gratuitous transfers); both are encoded.
* CIMI 3 n.º 2: "e estejam a ter, de facto, esta afetação" qualifies only the second case (land that can only yield
  farming income), since land that can yield no income cannot have that use.
* CIMI 3 and 6: land outside an urban area on which building is forbidden is rustic by 3 n.º 1 and listed as urban by 6
  n.º 6 c) (`vedado_fora_rustico`). CIMI 4 settles it: urban is only what is not rustic.
* CIMI 11 n.º 2 a) withdraws the exemption from business-like services "do Estado" and does not name those of the
  autonomous regions; encoded to the letter. In n.º 3, "ou se encontrem integrados em procedimento" is read as an
  alternative to the rest of the definition; `semUtilizacao_leituras` gives the cases where the other reading differs.
* CIMI 11-B n.º 7: "o tempo entretanto decorrido" is read as running from the final decision to the communication.
* CIMI 13-A n.º 3: an update effective on 1 January of year Y does not touch the IMI of year Y-1, assessed in
  February to April of Y on the register of 31 December (CIMI 113 n.ºs 1 and 2).
* CIMI 13 n.º 1 g) and j): a use other than housing (11-B n.º 3) has its own alínea, j), so the period is 60 days, not the
  30 that n.º 5 sets for the general case of g), even if the exemption is still running.
* CIMI 25 i): "restantes despesas" is read as every cost except the interest on working capital, which CIMI 24 lists
  apart from the "despesas".

## Findings
* Decree 15-O n.º 1 (`isento_em_2011_paga_menos`): the cap starts from "a colecta do IMI devido no ano imediatamente
  anterior"; the words "ou que o devesse ser, no caso de prédios isentos" appear only in alínea b). A building whose
  exemption ended in 2011 starts from zero and pays less than an identical one that was always taxed. Decree 25 n.º 1 has
  those words in the starting point too. Depends on "devido" not covering the tax an exempt building would have paid.
* Decree 27 n.ºs 1 b) and 2 b) (`remissao_17_3_sem_valor`, `imt_arrendado_so_preco`): they take the value of let
  buildings from "n.º 3 do artigo 17.º". Since Lei 6/2006 (decree, 6) rewrote 17, n.º 3 gives a value only when the
  landlord asked for the valuation, could not raise the rent because of the state of the building, and the 3rd year has
  come. In every other case the reference gives nothing, and one has to fall back on the general rules (CIMT 12, stamp
  duty code 13). Depends on reading the reference as one to the present n.º 3. It mattered until the general valuation
  ended the regime.
* CIMI 3, 4 and 6 (`terreno_sem_especie_iff`): land outside an urban area whose normal use is commercial or industrial,
  with no relevant building and no licence or municipal communication, is urban but fits no kind of urban prédio in CIMI 6, so
  CIMI 46 does not say how to value it. Depends on CIMI 6 n.º 6 being a closed list.
* CIMI 25 j) (`majoracao_reduz_iff`): raising the EURIBOR by 30 % lowers it whenever it is negative. Depends on there
  being no floor, and the article sets none.

## Left out
Decree 13 n.º 3 (duty to cooperate, beyond the 15 days), 15-F n.ºs 3 and 6 (addressee of the request, notification), 16 n.º 2 (the coefficient table is in a portaria: parameter), 20
n.º 5 (reference to the CPPT); CIMI 13 n.ºs 4 and 7, 25 a), c) (local custom and insurers' tables fix
the amounts, which are inputs), 62 n.º 4.
Decree 18 is triaged: Lei 6/2006 revoked it, although the DB still shows it as in force.
-/

namespace Law.Acts.DL_287_2003.P001

open Law.Prazos (addMonths)

/-- Date of publication, from the title of the act in the DB. -/
def publicacao : Date := ⟨2003, 11, 12⟩
/-- Entry into force of the CIMI (decree 32 n.º 1). -/
def entradaCIMI : Date := ⟨2003, 12, 1⟩

/-! ## Decree 13 — elements for valuations -/

/-- Source: DL 287/2003 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Last day to approve the elements of CIMI 62 n.º 1
a) to d): 180 days from publication. -/
def prazoElementos : Date := publicacao.addDays 180

/-- Source: DL 287/2003 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Last day for the plans of CIMI 128 b) to reach the
tax offices of the municipality: 30 days from publication. -/
def prazoPlantas : Date := publicacao.addDays 30

/-- Source: DL 287/2003 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The proposals are sent to the municipal council
first; it has 15 days to give its opinion. Whether an opinion given on `parecer` is in time. -/
def parecerCamaraEmTempo (remessa parecer : Date) : Bool := decide (parecer ≤ remessa.addDays 15)

/-- The two periods in calendar dates; the elements could be approved more than five months after the CIMI started. -/
theorem elementos_depois_do_CIMI :
    prazoPlantas = ⟨2003, 12, 12⟩ ∧ prazoElementos = ⟨2004, 5, 10⟩ ∧ addMonths entradaCIMI 5 < prazoElementos := by
  decide +kernel

/-! ## Decree 14 — sewer maintenance charges -/

/-- The IMI rate (milli-percent) on which the ceiling is computed. For b) and c) it is the rate fixed by the
municipality, or the one applicable under the final part of CIMI 112 n.º 8. -/
inductive TaxaIMI
  | alineaB (t : Int)
  | alineaC (t : Int)
  /-- The rate provided for in CIMI 112 n.º 3. -/
  | n3 (t : Int)

/-- Source: DL 287/2003 [decreto] art. 14 n.ºs 1 and 2 (vigor 1900-01-01). Ceiling of a sewer charge computed on the tax
value of an urban building, in eighths of a milli-percent: a quarter of the rate in cases b) and n.º 3, an eighth in
case c). -/
def limiteEsgotos8 : TaxaIMI → Int
  | .alineaB t => 2 * t
  | .alineaC t => t
  | .n3 t => 2 * t

/-- Source: DL 287/2003 [decreto] art. 14 n.ºs 1 and 2 (vigor 1900-01-01). Whether a charge of `taxa` milli-percent is
within the ceiling. -/
def taxaEsgotosValida (base : TaxaIMI) (taxa : Int) : Bool := decide (8 * taxa ≤ limiteEsgotos8 base)

/-- With the present CIMI 112 n.º 3 (rate c) tripled for vacant buildings and ruins), the ceiling of the charge is
multiplied by six, not by three. -/
theorem devoluto_teto_seis_vezes (t : Int) : limiteEsgotos8 (.n3 (3 * t)) = 6 * limiteEsgotos8 (.alineaC t) := by
  simp only [limiteEsgotos8]; omega

/-! ## Decree 15 — general valuation -/

/-- Source: DL 287/2003 [decreto] art. 15 n.º 4 (vigor 2011-12-01). Last day for the general valuation of urban
buildings: 10 years after the entry into force of the CIMI. -/
def prazoAvaliacaoGeral : Date := addMonths entradaCIMI 120

/-- Source: DL 287/2003 [decreto] art. 15 n.º 5 (vigor 2011-12-01). Amount set aside for the valuation services, in units
of 10⁻⁵ cent: the percentage fixed by portaria (none above 5 % is valid) of the IMI collected in a year, only for the
years in which a general valuation of urban or rustic property is carried out. -/
def verbaAvaliacoes (anoDeAvaliacaoGeral : Bool) (imiCobrado : Int) (percentagem : Int) : Option Int :=
  if 0 ≤ percentagem ∧ percentagem ≤ 5000 then
    some (if anoDeAvaliacaoGeral then imiCobrado * percentagem else 0)
  else none

/-- Source: DL 287/2003 [decreto] art. 15 n.ºs 9 and 10 (vigor 2011-12-01). Buildings covered by the general valuation
(governed by 15-A to 15-P): urban, and on 1 December 2011 neither valued nor with a valuation procedure started under the
CIMI. -/
def abrangidoAvaliacaoGeral (urbano avaliadoEm2011_12_01 procedimentoIniciadoEm2011_12_01 : Bool) : Bool :=
  urbano && !avaliadoEm2011_12_01 && !procedimentoIniciadoEm2011_12_01

example : prazoAvaliacaoGeral = ⟨2013, 12, 1⟩ := by decide

/-! ## Decree 15-C — start of the procedure -/

inductive MeioEnvio
  | eletronico | papel
  deriving DecidableEq

/-- Source: DL 287/2003 [decreto] art. 15-C n.ºs 2 and 3 (vigor 2011-12-01). How, and until when, the municipal council
sends the documents of CIMI 37 n.ºs 2 and 3: electronically or, where that is not possible, on paper, in both cases
within the 10 days after the request. The request comes in a procedure started by the central tax services (n.º 1). -/
def envioDocumentos (solicitacao : Date) (eletronicoPossivel : Bool) : MeioEnvio × Date :=
  (if eletronicoPossivel then .eletronico else .papel, solicitacao.addDays 10)

inductive QuemDeterminaAreas
  | camaraComProprietarios | peritoLocal
  deriving DecidableEq

/-- Source: DL 287/2003 [decreto] art. 15-C n.ºs 4 and 5 (vigor 2011-12-01). Who determines the gross building area and
the area beyond the footprint: the council, with the owners, when the documents cannot be delivered; and the local
expert, on site, whenever necessary, whatever the council has done. -/
def determinacaoAreas (entregaImpossivel peritoNecessario : Bool) : List QuemDeterminaAreas :=
  (if entregaImpossivel then [.camaraComProprietarios] else []) ++ (if peritoNecessario then [.peritoLocal] else [])

/-! ## Decree 15-F — second valuation -/

inductive Requerente
  | sujeitoPassivo | camaraMunicipal | chefeFinancas
  deriving DecidableEq

/-- Source: DL 287/2003 [decreto] art. 15-F n.º 1 (vigor 2011-12-01). Whether a second valuation asked for (by the
taxpayer or the council) or started (by the head of the tax office) on `pedido` is in time. For all three, the 30 days
run from the notification of the taxpayer. -/
def segundaAvaliacaoTempestiva (_quem : Requerente) (discorda : Bool) (notificacaoSujeitoPassivo pedido : Date) : Bool :=
  discorda && decide (pedido ≤ notificacaoSujeitoPassivo.addDays 30)

/-- Source: DL 287/2003 [decreto] art. 15-F n.º 2 (vigor 2011-12-01). The second valuation, by one independent expert
designated by the CNAPU, is concluded within 60 days of the entry of the request. -/
def prazoConclusaoSegunda (entradaPedido : Date) : Date := entradaPedido.addDays 60

/-- Source: DL 287/2003 [decreto] art. 15-F n.ºs 4 and 5 (vigor 2011-12-01). Costs borne by the party that asked for the
second valuation, with a minimum of 2 UC: the taxpayer if the contested value is kept or goes up, the council if it is
kept or goes down. `none`: that party bears nothing. The article has no rule on costs for the head of the tax office. -/
def despesasSegunda (uc despesas contestado resultado : Int) : Requerente → Option Int
  | .sujeitoPassivo => if contestado ≤ resultado then some (max (2 * uc) despesas) else none
  | .camaraMunicipal => if resultado ≤ contestado then some (max (2 * uc) despesas) else none
  | .chefeFinancas => none

/-- If both the taxpayer and the council asked, at least one of them pays, and both do iff the value is kept. -/
theorem despesas_ambos (uc d c r : Int) :
    ((despesasSegunda uc d c r .sujeitoPassivo).isSome ∨ (despesasSegunda uc d c r .camaraMunicipal).isSome) ∧
    (((despesasSegunda uc d c r .sujeitoPassivo).isSome ∧ (despesasSegunda uc d c r .camaraMunicipal).isSome) ↔ c = r) := by
  simp only [despesasSegunda]
  by_cases h1 : c ≤ r <;> by_cases h2 : r ≤ c <;> simp [h1, h2] <;> omega

/-! ## Decree 15-O — safeguard of urban buildings -/

/-- Source: DL 287/2003 [decreto] art. 15-O n.º 1 (vigor 2011-12-01). Ceiling of the year's IMI, in thirds of a cent:
the IMI due the year before (`anterior3`, also in thirds) plus the greater of 75 € and one third of the difference
between the IMI on the new value (`novo`) and the IMI due for 2011, or that would have been due had the building not
been exempt (`de2011`). -/
def tetoN1 (anterior3 : Int) (novo de2011 : Int) : Int := anterior3 + max (3 * 7500) (novo - de2011)

/-- Source: DL 287/2003 [decreto] art. 15-O n.º 2 (vigor 2011-12-01). Ceiling for low-income households, in thirds of a
cent: the IMI due the year before plus 75 €. -/
def tetoN2 (anterior3 : Int) : Int := anterior3 + 3 * 7500

/-- Source: DL 287/2003 [decreto] art. 15-O n.º 3 (vigor 2011-12-01). Ceiling for those who no longer benefit from n.º 2,
in thirds of a cent: as n.º 1, with the difference measured from the IMI due the year before. -/
def tetoN3 (anterior novo : Int) : Int := 3 * anterior + max (3 * 7500) (novo - anterior)

structure Predio15O where
  objetoAvaliacaoGeral : Bool
  /-- Own and permanent home of the taxpayer or of the household. -/
  habitacaoPropriaPermanente : Bool
  /-- Taxable income for IRS in the previous year. -/
  rendimentoColetavel : Int
  /-- The taxpayer benefited from n.º 2 before. -/
  beneficiouDoN2 : Bool
  /-- Vacant or ruined, CIMI 112 n.º 3. -/
  devolutoOuRuina : Bool
  /-- Owned by an entity of CIMI 112 n.º 4 (more favourable tax regime). -/
  entidade112n4 : Bool
  /-- The IMI taxpayer changed after 31 December 2011. -/
  mudouSujeitoPassivo : Bool
  /-- ... by a transfer on death to the spouse, descendants or ascendants. -/
  porMorteFamiliaProxima : Bool
  /-- ... who expressly declared they do not want the regime. -/
  vontadeContraria : Bool

/-- Source: DL 287/2003 [decreto] art. 15-O n.º 4 (vigor 2011-12-01). Buildings outside the safeguard. -/
def excluido15O (p : Predio15O) : Bool :=
  p.devolutoOuRuina || p.entidade112n4 ||
    (p.mudouSujeitoPassivo && !(p.porMorteFamiliaProxima && !p.vontadeContraria))

/-- Source: DL 287/2003 [decreto] art. 15-O n.ºs 1 to 4 (vigor 2011-12-01). Ceiling, in thirds of a cent, of the IMI for
the year `ano` (assessed in the following year); `none` if there is none. `semLimiteDeAnos` selects the reading of n.ºs 2
and 3: true, they apply in every year from 2012 on; false, only in the years of n.º 1. -/
def teto15O (semLimiteDeAnos : Bool) (p : Predio15O) (ano : Nat) (anterior novo de2011 : Int) : Option Int :=
  let bienio := ano == 2012 || ano == 2013
  let anosN2 := bienio || (semLimiteDeAnos && decide (2012 ≤ ano))
  if !p.objetoAvaliacaoGeral || excluido15O p then none
  else if anosN2 && p.habitacaoPropriaPermanente && decide (p.rendimentoColetavel ≤ 489800) then some (tetoN2 (3 * anterior))
  else if anosN2 && p.beneficiouDoN2 then some (tetoN3 anterior novo)
  else if bienio then some (tetoN1 (3 * anterior) novo de2011)
  else none

/-- IMI of the year in thirds of a cent: the assessed amount `coleta`, limited by the ceiling. -/
def coletaLimitada (coleta : Int) (teto : Option Int) : Int :=
  match teto with
  | some t => min (3 * coleta) t
  | none => 3 * coleta

/-- IMI (thirds of a cent) for 2012 and 2013 under n.º 1, with a constant rate, from the IMI `h` of 2011. -/
def n1Ano2012 (h n : Int) : Int := min (3 * n) (tetoN1 (3 * h) n h)
def n1Ano2013 (h n : Int) : Int := min (3 * n) (tetoN1 (n1Ano2012 h n) n h)

/-- The end of n.º 1 is not a cliff: at a constant rate, the uncapped increase of 2014 is never more than the increase
the ceiling would have allowed. -/
theorem n1_sem_salto_2014 (h n : Int) : 3 * n - n1Ano2013 h n ≤ max (3 * 7500) (n - h) := by
  simp only [n1Ano2013, n1Ano2012, tetoN1]; omega

/-- Under the two-year reading of n.º 2, a low-income household whose IMI rises by more than 150 € is protected by 75 €
in each of 2012 and 2013 and takes all the rest at once in 2014. -/
theorem n2_bienio_salto (h n : Int) (hd : h + 15000 ≤ n) :
    3 * n - min (3 * n) (tetoN2 (min (3 * n) (tetoN2 (3 * h)))) = 3 * (n - h - 15000) := by
  simp only [tetoN2]; omega

/-- FINDING. Two identical buildings, IMI `h` in 2011 and `n` after the valuation. One was exempt in 2011, so nothing was
"devido" in that year, and is taxed from 2012. Where the ceiling of the other one binds, the formerly exempt building
pays exactly `h` less for 2012. -/
theorem isento_em_2011_paga_menos (h n : Int) (hh : 0 ≤ h) (liga : tetoN1 (3 * h) n h ≤ 3 * n) :
    coletaLimitada n (some (tetoN1 (3 * h) n h)) - coletaLimitada n (some (tetoN1 0 n h)) = 3 * h := by
  simp only [coletaLimitada, tetoN1] at *; omega

/-! ## Decree 16 — updating of the tax value -/

/-- Source: DL 287/2003 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A coefficient table (year to hundredths), fixed by
portaria, is valid iff every coefficient is between 1 and 44,21. -/
def tabelaValida (coef : Nat → Nat) : Prop := ∀ ano, 100 ≤ coef ano ∧ coef ano ≤ 4421

structure PredioAntigo where
  anoInscricao : Nat
  /-- Registered value without any correction made after 1970 or after the year of registration (n.º 4). -/
  valorExpurgado : Nat
  /-- For a building that was let: day it stopped being let, value resulting from the rent, year of the last rent update. -/
  arrendamentoFindo : Option (Date × Nat × Nat)

/-- Source: DL 287/2003 [decreto] art. 16 n.ºs 3 to 5 (vigor 1900-01-01). Value to be updated and year whose coefficient
applies: 1970 for buildings registered up to 1970, the year of registration for later ones; for a building that stopped
being let by 31 December 1988, the value resulting from the rent and the year of its last update. -/
def valorEAno (p : PredioAntigo) : Nat × Nat :=
  match p.arrendamentoFindo with
  | some (fim, valorRenda, anoRenda) =>
      if fim ≤ ⟨1988, 12, 31⟩ then (valorRenda, anoRenda) else (p.valorExpurgado, max 1970 p.anoInscricao)
  | none => (p.valorExpurgado, max 1970 p.anoInscricao)

/-- Source: DL 287/2003 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Tax value for IMI of an urban building, in hundredths
of the unit of the registered value, until the general valuation is carried out (`none` afterwards: the value is then that
of the valuation). -/
def vptAtualizado (coef : Nat → Nat) (avaliacaoGeralFeita : Bool) (p : PredioAntigo) : Option Nat :=
  if avaliacaoGeralFeita then none else some ((valorEAno p).1 * coef (valorEAno p).2)

/-- With any valid table the update never lowers a value and multiplies it by 44,21 at most. -/
theorem atualizacao_limites (coef : Nat → Nat) (h : tabelaValida coef) (p : PredioAntigo) :
    ∀ v ∈ vptAtualizado coef false p, 100 * (valorEAno p).1 ≤ v ∧ v ≤ 4421 * (valorEAno p).1 := by
  intro v hv
  simp [vptAtualizado] at hv
  subst hv
  have := h (valorEAno p).2
  rw [Nat.mul_comm (valorEAno p).1]
  exact ⟨Nat.mul_le_mul_right _ this.1, Nat.mul_le_mul_right _ this.2⟩

/-! ## Decree 17 — let urban buildings -/

/-- A valuation under CIMI 38 of a let building. -/
structure AvaliacaoArrendado where
  ano : Nat
  vpt38 : Int
  /-- When the rent is raised in stages (Lei 6/2006, 38): updated rent of the year and maximum new rent. -/
  faseada : Option (Int × Int)
  /-- The landlord asked for the valuation in order to raise the rent. -/
  requeridaPeloSenhorio : Bool
  /-- The rent cannot be raised because of the state of conservation of the building. -/
  atualizacaoImpedida : Bool

/-- Source: DL 287/2003 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The value given by n.º 3 for the year `ano`: the CIMI 38
value, if the landlord asked for the valuation, could not raise the rent because of the state of the building, and the
3rd year after that of the valuation has come. -/
def valor17n3 (av : Option AvaliacaoArrendado) (ano : Nat) : Option Int :=
  match av with
  | some a => if a.requeridaPeloSenhorio && a.atualizacaoImpedida && decide (a.ano + 3 ≤ ano) then some a.vpt38 else none
  | none => none

/-- Source: DL 287/2003 [decreto] art. 17 n.ºs 1 to 5 (vigor 1900-01-01). Value on which the IMI of a let building falls
in the year `ano`, as a fraction (numerator, denominator). `vpt16` is the value updated under the previous article,
`anoNRAU` the year Lei 6/2006 entered into force, `contratoAntigo` whether the contract is still in force and rents were
paid under it until 31 December 2001.
* valued: the CIMI 38 value or, with a staged rise, the part of it equal to updated rent / maximum rent (n.º 2);
* valued at the landlord's request with the rise blocked: the CIMI 38 value only from the 3rd year on (n.º 3);
* not valued, in the year `anoNRAU`, old contract: 12 annual rents, if lower than `vpt16` (n.º 4);
* otherwise: `vpt16` (n.ºs 1 and 5). -/
def base17 (vpt16 rendaAnual : Int) (contratoAntigo : Bool) (anoNRAU : Nat) (av : Option AvaliacaoArrendado)
    (ano : Nat) : Int × Int :=
  match av with
  | some a =>
      if ano < a.ano then semAvaliacao
      else if a.requeridaPeloSenhorio && a.atualizacaoImpedida then
        (match valor17n3 av ano with | some v => (v, 1) | none => (vpt16, 1))
      else match a.faseada with
        | some (rendaAtualizada, rendaMaxima) => (a.vpt38 * rendaAtualizada, rendaMaxima)
        | none => (a.vpt38, 1)
  | none => semAvaliacao
where
  semAvaliacao : Int × Int :=
    if ano == anoNRAU && contratoAntigo then (min (12 * rendaAnual) vpt16, 1) else (vpt16, 1)

/-- Without a valuation, the factor-12 value lasts for a single year: the next year the base is `vpt16` again. -/
theorem factor12_um_ano (vpt16 renda : Int) (anoNRAU : Nat) :
    base17 vpt16 renda true anoNRAU none anoNRAU = (min (12 * renda) vpt16, 1) ∧
    ∀ ano, anoNRAU < ano → base17 vpt16 renda true anoNRAU none ano = (vpt16, 1) := by
  constructor
  · simp [base17, base17.semAvaliacao]
  · intro ano h
    have : ¬ ano = anoNRAU := by omega
    simp [base17, base17.semAvaliacao, this]

/-! ## Decree 20 — complaint against the update -/

/-- What starts the period for a taxpayer. -/
inductive InicioReclamacao
  /-- End of the period for voluntary payment of the first or only instalment. -/
  | termoPagamento (d : Date)
  /-- The payment document was issued in another person's name: day of the summons in the tax enforcement. -/
  | citacaoExecucao (d : Date)
  /-- Building exempt from IMI. -/
  | predioIsento

/-- Source: DL 287/2003 [decreto] art. 20 n.ºs 2 and 3 (vigor 1900-01-01). Last day to complain: 90 days from the end of
voluntary payment, from the summons, or from 30 April 2004 for exempt buildings. -/
def prazoReclamacao : InicioReclamacao → Date
  | .termoPagamento d => d.addDays 90
  | .citacaoExecucao d => d.addDays 90
  | .predioIsento => (Date.mk 2004 4 30).addDays 90

/-- The updates that can be challenged, and what was not listed. -/
inductive OrigemValor
  | art16 | art17n1 | art17Outros | art19

/-- Source: DL 287/2003 [decreto] art. 20 n.ºs 1 to 3 (vigor 1900-01-01). Whether a complaint against the result of an
update is admissible on the day `d`: only updates under 16, 17 n.º 1 and 19; any ground of fact or law will do. The right to go to court is not affected (n.º 5). -/
def reclamacaoAdmissivel (o : OrigemValor) (i : InicioReclamacao) (d : Date) : Bool :=
  (match o with | .art17Outros => false | _ => true) && decide (d ≤ prazoReclamacao i)

/-- Source: DL 287/2003 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Whether the taxpayer can still ask, on the day `d`, for
the value to be determined by a valuation under the CIMI: same periods as the complaint. Unlike n.º 1, n.º 4 does not limit
the request to values coming from certain articles. -/
def pedidoAvaliacaoAdmissivel (i : InicioReclamacao) (d : Date) : Bool := decide (d ≤ prazoReclamacao i)

example : prazoReclamacao .predioIsento = ⟨2004, 7, 29⟩ := by decide

/-! ## Decree 23 and 24 -/

/-- Source: DL 287/2003 [decreto] art. 23 n.ºs 1 and 2 (vigor 1900-01-01). Whether RGIT 117 applies to a taxpayer who did
not identify the buildings with the tax number within six months of the entry into force of the decree. Nothing is due from
one who had done so before. -/
def infracaoNIF (entradaEmVigor : Date) (jaIdentificados : Bool) (identificacao : Option Date) (hoje : Date) : Bool :=
  !jaIdentificados &&
    match identificacao with
    | some d => decide (addMonths entradaEmVigor 6 < d)
    | none => decide (addMonths entradaEmVigor 6 < hoje)

/-- Source: DL 287/2003 [decreto] art. 24 (vigor 1900-01-01). Whether the communication of the municipal decisions on the
IMI rates entered the tax authority in time in the year the CIMI entered into force: by 31 December of that year. -/
def comunicacaoTaxas2003EmTempo (entrada : Date) : Bool := decide (entrada ≤ ⟨entradaCIMI.y, 12, 31⟩)

/-! ## Decree 27 — base of IMT and stamp duty -/

/-- The transferred property. `arrendadoAntigo`: let by 31 December 2001 and still let on the day of the assessment. -/
inductive Transmitido
  | urbano (vptMatriz : Int) (primeiraTransmissao : Bool) (avaliacaoDefinitiva : Option Int)
  | urbanoArrendadoAntigo (valor17 : Option Int)
  | rustico (vptMatriz : Int) (fator : Nat)

/-- Source: DL 287/2003 [decreto] art. 27 n.º 1 (vigor 1900-01-01). When the special rules below apply: the value was
determined under the old code (Contribuição Predial) and the general valuation has not been carried out. -/
def regime27 (valorDoCodigoAntigo avaliacaoGeralFeita : Bool) : Bool := valorDoCodigoAntigo && !avaliacaoGeralFeita

/-- Source: DL 287/2003 [decreto] art. 27 n.º 1 c) (vigor 1900-01-01). Valid monetary correction factor (hundredths). -/
def fatorRusticoValido (f : Nat) : Prop := f ≤ 4421

/-- Source: DL 287/2003 [decreto] art. 27 n.º 1 a) (vigor 1900-01-01). Provisional base for an urban building: the greater
of the value in the deed and the value in the register, in hundredths of a cent. -/
def baseIMTProvisoria (contrato vptMatriz : Int) : Int := 100 * max contrato vptMatriz

/-- Source: DL 287/2003 [decreto] art. 27 n.º 1 a), b), c) (vigor 1900-01-01). Base of the IMT, in hundredths of a cent:
a) the provisional base, corrected, for the first transfer after the CIMT, once the value of the valuation is final;
b) the greater of the price and the value of 17 n.º 3 (only the price when that rule gives no value);
c) the greater of the value in the deed and the register value multiplied by the correction factor. -/
def baseIMT (contrato : Int) : Transmitido → Int
  | .urbano m primeira av =>
      match primeira, av with
      | true, some v => 100 * max contrato v
      | _, _ => baseIMTProvisoria contrato m
  | .urbanoArrendadoAntigo v => match v with
      | some x => 100 * max contrato x
      | none => 100 * contrato
  | .rustico m f => max (100 * contrato) (m * (f : Int))

/-- Source: DL 287/2003 [decreto] art. 27 n.º 2 a), b), c) (vigor 1900-01-01). Base of the stamp duty, in hundredths of a
cent: value of the valuation; value of 17 n.º 3; updated register value. The price plays no part. `none` when the
provision referred to gives no value. -/
def baseSelo : Transmitido → Option Int
  | .urbano _ _ av => av.map (100 * ·)
  | .urbanoArrendadoAntigo v => v.map (100 * ·)
  | .rustico m f => some (m * (f : Int))

/-- Source: DL 287/2003 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Whether the acquirer must file the CIMI 37 declaration
together with that of CIMT 19: a transfer for IMT that does not change the IMI taxpayer. -/
def declaracaoConjunta (transmissaoIMT mudaSujeitoPassivoIMI : Bool) : Bool := transmissaoIMT && !mudaSujeitoPassivoIMI

/-- The same duty in the wording given by DL 211/2005 (decree, 6): transfers for stamp duty count too, and the duty also
falls on the cabeça-de-casal or the beneficiary of a gratuitous transfer. -/
def declaracaoConjunta2005 (transmissaoIMT transmissaoSelo mudaSujeitoPassivoIMI : Bool) : Bool :=
  (transmissaoIMT || transmissaoSelo) && !mudaSujeitoPassivoIMI

/-- Source: DL 287/2003 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Value for IMI: that of the valuation made on such a
declaration counts only once the IMI taxpayer has changed. -/
def valorIMIAposDeclaracao (anterior avaliado : Int) (mudouSujeitoPassivo : Bool) : Int :=
  if mudouSujeitoPassivo then avaliado else anterior

/-- FINDING. 17 n.º 3, as rewritten by Lei 6/2006, gives a value iff the landlord asked for the valuation, the rise of the
rent is blocked and the 3rd year has come. -/
theorem remissao_17_3_sem_valor (av : Option AvaliacaoArrendado) (ano : Nat) :
    (valor17n3 av ano).isSome ↔
      ∃ a, av = some a ∧ a.requeridaPeloSenhorio = true ∧ a.atualizacaoImpedida = true ∧ a.ano + 3 ≤ ano := by
  cases av with
  | none => simp [valor17n3]
  | some a =>
    by_cases h : (a.requeridaPeloSenhorio && a.atualizacaoImpedida && decide (a.ano + 3 ≤ ano)) = true
    · simp only [valor17n3, h]; simp at h; simp [h]
    · simp only [valor17n3, h]; simp at h ⊢; intro h1 h2; have := h h1 h2; omega

/-- FINDING. For a let building never valued under the CIMI, n.º 1 b) leaves only the price and n.º 2 b) gives no base for
stamp duty. -/
theorem imt_arrendado_so_preco (contrato : Int) (ano : Nat) :
    baseIMT contrato (.urbanoArrendadoAntigo (valor17n3 none ano)) = 100 * contrato ∧
    baseSelo (.urbanoArrendadoAntigo (valor17n3 none ano)) = none := ⟨rfl, rfl⟩

/-! ## CIMI 2 — the concept of prédio -/

/-- Source: DL 287/2003 [anexo] art. 2 n.ºs 2 and 3 (vigor 1900-01-01). Permanence of a building, even one movable by
nature: it exists when the building serves non-transitory purposes, and is presumed when the building has stood in the same
place for more than one year. `presuncaoIlidida`: the presumption was rebutted. -/
def caracterPermanente (afetoFinsNaoTransitorios maisDeUmAnoNoLocal presuncaoIlidida : Bool) : Bool :=
  afetoFinsNaoTransitorios || (maisDeUmAnoNoLocal && !presuncaoIlidida)

inductive Realidade
  /-- A fraction of territory, with the waters, plantations and permanent buildings that are part of it or stand on it. -/
  | territorio
  /-- Waters, plantations or buildings taken by themselves. `autonomiaEconomica`: economically autonomous from the land
  they stand on. -/
  | incorporado (permanente autonomiaEconomica : Bool)
  /-- A unit of a building in horizontal property. -/
  | fracaoAutonoma

/-- Source: DL 287/2003 [anexo] art. 2 n.ºs 1 and 4 (vigor 1900-01-01). Whether something is a prédio. It must belong to the
estate of a natural or legal person and normally have economic value; waters, plantations and buildings taken by themselves
must also be permanent and economically autonomous from the land, and are then a prédio even if the land belongs to another
estate or is not of a patrimonial nature ("embora": not a further condition). Each unit in horizontal property is a prédio. -/
def ePredio (noPatrimonioDePessoa valorEconomico : Bool) : Realidade → Bool
  | .territorio => noPatrimonioDePessoa && valorEconomico
  | .incorporado perm auton => noPatrimonioDePessoa && valorEconomico && perm && auton
  | .fracaoAutonoma => true

/-! ## CIMI 3 — rustic property -/

/-- Source: DL 287/2003 [anexo] art. 3 n.º 4 (vigor 2020-04-01). Whether a place is in an urban area: inside a perimeter
fixed by law, or in a nucleus of at least 10 dwellings served by streets of public use, within 50 m of the axis of the
street (across) and 20 m of the last building (along it). Distances in centimetres. -/
def emAglomerado (perimetroLegal : Bool) (fogos : Nat) (arruamentosPublicos : Bool) (aoEixo aUltimaEdificacao : Nat) : Bool :=
  perimetroLegal || (decide (10 ≤ fogos) && arruamentosPublicos && decide (aoEixo ≤ 5000) && decide (aUltimaEdificacao ≤ 2000))

inductive Afetacao
  | agricola | outra | nenhuma
  deriving DecidableEq

/-- Income the land may yield under a legally approved provision. -/
inductive RendimentosPermitidos
  | nenhum | soAgricolas | outros
  deriving DecidableEq

inductive Construcoes
  | nenhuma
  /-- Only accessory, without economic autonomy and of low value. -/
  | acessorias
  | relevantes
  deriving DecidableEq

structure Terreno where
  dentroAglomerado : Bool
  /-- CIMI 6 n.º 3 a): licence or favourable prior communication of allotment or building. -/
  licenciado : Bool
  /-- CIMI 6 n.º 3 b): communicated by the municipality as fit for building. -/
  comunicadoApto : Bool
  /-- CIMI 6 n.º 4: the competent bodies forbid allotment and building. -/
  vedado : Bool
  /-- The normal use of the land yields commercial and industrial income. -/
  destinoComercialIndustrial : Bool
  /-- Actual use; `agricola` is one yielding agricultural, forestry or livestock income (as defined for IRS, n.º 5). -/
  afetacao : Afetacao
  destinoNormalAgricola : Bool
  rendimentos : RendimentosPermitidos
  construcoes : Construcoes

/-- Helper, from CIMI 6 n.ºs 3 and 4: building land. -/
def terrenoConstrucao (t : Terreno) : Bool := (t.licenciado || t.comunicadoApto) && !t.vedado
/-- Helper, from CIMI 6 n.ºs 3, 4 and 6 c): land taken out of n.º 3 by n.º 4. -/
def excecionadoN4 (t : Terreno) : Bool := (t.licenciado || t.comunicadoApto) && t.vedado

/-- Source: DL 287/2003 [anexo] art. 3 n.º 1 (vigor 2020-04-01). Land outside an urban area that is rustic: neither building
land nor normally destined to commercial or industrial income, and either a) used for farming or, with no actual use,
normally destined to it, or b) otherwise, not built on or with accessory buildings only. -/
def rusticoN1 (t : Terreno) : Bool :=
  let a := t.afetacao == .agricola || (t.afetacao == .nenhuma && t.destinoNormalAgricola)
  let b := !a && t.construcoes != .relevantes
  !t.dentroAglomerado && !terrenoConstrucao t && !t.destinoComercialIndustrial && (a || b)

/-- Source: DL 287/2003 [anexo] art. 3 n.º 2 (vigor 2020-04-01). Land inside an urban area that is rustic: by force of law it
can yield no income, or only farming income and is in fact so used. -/
def rusticoN2 (t : Terreno) : Bool :=
  t.dentroAglomerado && (t.rendimentos == .nenhum || (t.rendimentos == .soAgricolas && t.afetacao == .agricola))

/-- Source: DL 287/2003 [anexo] art. 3 n.ºs 1 and 2 (vigor 2020-04-01). Rustic land. -/
def terrenoRustico (t : Terreno) : Bool := rusticoN1 t || rusticoN2 t

/-- Source: DL 287/2003 [anexo] art. 3 n.º 3 a) (vigor 2020-04-01). A building is rustic when it stands on rustic land and is
directly used to produce agricultural, forestry or livestock income. -/
def edificioRustico (t : Terreno) (diretamenteAfetoProducaoAgricola : Bool) : Bool :=
  terrenoRustico t && diretamenteAfetoProducaoAgricola

/-- Source: DL 287/2003 [anexo] art. 3 n.º 3 b) (vigor 2020-04-01). Waters and plantations (not buildings) are
rustic in the situations of CIMI 2 n.º 1, that is, when taken by themselves they are a prédio. -/
def aguasPlantacoesRusticas (noPatrimonioDePessoa valorEconomico permanente autonomiaEconomica : Bool) : Bool :=
  ePredio noPatrimonioDePessoa valorEconomico (.incorporado permanente autonomiaEconomica)

/-- Helper, from CIMI 6 n.ºs 1 c), 1 d), 6 a) and 6 c): the land (not a building) fits a kind of urban prédio. -/
def temEspecieUrbana (t : Terreno) : Bool :=
  terrenoConstrucao t || (t.dentroAglomerado && !rusticoN2 t) || excecionadoN4 t

/-- FINDING. Land without a relevant building that is not rustic (hence urban, CIMI 4) and fits no kind of urban prédio in
CIMI 6: exactly the land outside an urban area with a normal commercial or industrial use and neither a licence nor a
municipal communication. -/
theorem terreno_sem_especie_iff (t : Terreno) (h : t.construcoes ≠ .relevantes) :
    (terrenoRustico t = false ∧ temEspecieUrbana t = false) ↔
      (t.dentroAglomerado = false ∧ t.licenciado = false ∧ t.comunicadoApto = false ∧ t.destinoComercialIndustrial = true) := by
  obtain ⟨d, l, c, v, i, a, n, r, k⟩ := t
  have hk : (k != Construcoes.relevantes) = true := by simpa using h
  simp only [terrenoRustico, rusticoN1, rusticoN2, temEspecieUrbana, terrenoConstrucao, excecionadoN4, hk]
  generalize (a == Afetacao.agricola || (a == Afetacao.nenhuma && n)) = A
  generalize (r == RendimentosPermitidos.nenhum || (r == RendimentosPermitidos.soAgricolas && a == Afetacao.agricola)) = R
  clear h hk
  revert d l c v i A R
  decide

/-- Farmland outside an urban area with a building licence but where building is forbidden meets both 3 n.º 1 and 6 n.º 6
c). CIMI 4 resolves the overlap: it is rustic. -/
theorem vedado_fora_rustico (t : Terreno) (h1 : t.dentroAglomerado = false) (h2 : excecionadoN4 t = true)
    (h3 : t.destinoComercialIndustrial = false) (h4 : t.afetacao = .agricola) : terrenoRustico t = true := by
  simp [excecionadoN4] at h2
  simp [terrenoRustico, rusticoN1, terrenoConstrucao, h1, h2, h3, h4]

/-! ## CIMI 11 — exempt public bodies -/

inductive Entidade
  | estado
  | regiaoAutonoma
  /-- A service, establishment or body (public institutes included, with or without legal personality) of the State or, if
  `regional`, of an autonomous region. `epeSaude`: hospital or health unit set up as an entidade pública empresarial. -/
  | servico (regional empresarial epeSaude : Bool)
  | autarquiaLocal
  /-- Association or federation of municipalities. -/
  | associacaoMunicipios (direitoPublico : Bool)
  | outra

structure ImovelPublico where
  /-- Private domain of the State or of a public institute. -/
  dominioPrivadoEstadoOuInstituto : Bool
  /-- Inactive, vacant or abandoned. -/
  inativo : Bool
  /-- Subject to one of the forms of administration of DL 280/2007, 52 n.º 2. -/
  emAdministracao : Bool
  /-- In a procedure leading to one. -/
  emProcedimento : Bool
  /-- Full consecutive years in that situation. -/
  anos : Nat

/-- Source: DL 287/2003 [anexo] art. 11 n.º 3 (vigor 2019-01-01). Unused public property: for at least 3 consecutive years,
idle and not put under a form of administration, or in a procedure leading to one. -/
def semUtilizacao (i : ImovelPublico) : Bool :=
  i.dominioPrivadoEstadoOuInstituto && decide (3 ≤ i.anos) && ((i.inativo && !i.emAdministracao) || i.emProcedimento)

/-- The other reading of n.º 3: "não tenham sido" also governs the procedure, which then keeps the exemption. -/
def semUtilizacaoAlternativa (i : ImovelPublico) : Bool :=
  i.dominioPrivadoEstadoOuInstituto && decide (3 ≤ i.anos) && i.inativo && !i.emAdministracao && !i.emProcedimento

/-- Source: DL 287/2003 [anexo] art. 11 n.ºs 1 and 2 (vigor 2019-01-01). Exemption from IMI of a public body for one
property. Business-like services of the State are excluded, except health units set up as entidades públicas empresariais
for the property where care is given (`cuidadosSaude`); so is unused public property. -/
def isento11 (e : Entidade) (cuidadosSaude : Bool) (i : ImovelPublico) : Bool :=
  !semUtilizacao i &&
    match e with
    | .estado | .regiaoAutonoma | .autarquiaLocal => true
    | .servico regional empresarial epe => !empresarial || regional || (epe && cuidadosSaude)
    | .associacaoMunicipios publica => publica
    | .outra => false

/-- The two readings of n.º 3 differ exactly on property that has been in a procedure for 3 years or more. -/
theorem semUtilizacao_leituras (i : ImovelPublico) :
    semUtilizacao i ≠ semUtilizacaoAlternativa i ↔
      (i.dominioPrivadoEstadoOuInstituto = true ∧ 3 ≤ i.anos ∧ i.emProcedimento = true) := by
  obtain ⟨a, b, c, d, n⟩ := i
  cases a <;> cases b <;> cases c <;> cases d <;> simp [semUtilizacao, semUtilizacaoAlternativa]

/-! ## CIMI 11-B — building land and prédios for housing -/

/-- Facts of a claim to the exemption. -/
structure Pedido11B where
  /-- n.º 1: building land and a prior-control procedure for works of construction; n.º 2: a prédio and a prior-control
  procedure for use (RJUE 4 n.º 5). True when the procedure fits the property. -/
  procedimentoAdequado : Bool
  /-- The procedure is for housing. -/
  habitacional : Bool
  inicioProcedimento : Date
  /-- Final decision, express or tacit. -/
  decisaoFinal : Option Date
  /-- Delivery at the tax office of the document proving the start of the procedure (n.º 4). -/
  comprovativo : Option Date
  /-- Acquired from an entity that already benefited (n.º 8). -/
  adquiridoDeBeneficiario : Bool
  /-- Tax domicile in a listed more favourable regime (n.º 9 a)). -/
  domicilioRegimeFavoravel : Bool
  /-- Controlled, directly or not, by an entity with such a domicile (n.º 9 b)). -/
  dominadaPorRegimeFavoravel : Bool

/-- Source: DL 287/2003 [anexo] art. 11-B n.ºs 1, 2, 4, 5, 8 and 9 (vigor 2023-10-07). Whether the exemption is running on
the day `d`: a housing procedure has started and is not yet decided, and the proof has been delivered. It starts on
delivery, not at the start of the procedure. -/
def isento11B (p : Pedido11B) (d : Date) : Bool :=
  p.procedimentoAdequado && p.habitacional && decide (p.inicioProcedimento ≤ d) &&
  (match p.decisaoFinal with | some fim => decide (d < fim) | none => true) &&
  (match p.comprovativo with | some c => decide (c ≤ d) | none => false) &&
  !p.adquiridoDeBeneficiario && !p.domicilioRegimeFavoravel && !p.dominadaPorRegimeFavoravel

/-- Source: DL 287/2003 [anexo] art. 11-B n.º 3 (vigor 2023-10-07). If a prédio in the situations of n.ºs 1 and 2
(`situacaoN1ouN2`) is put to a use other than housing, tax is assessed for the whole period since its acquisition: first and
last day of that period. -/
def periodoLiquidado (aquisicao hoje : Date) (situacaoN1ouN2 usoDiversoDeHabitacao : Bool) : Option (Date × Date) :=
  if situacaoN1ouN2 && usoDiversoDeHabitacao then some (aquisicao, hoje) else none

/-- Source: DL 287/2003 [anexo] art. 11-B n.ºs 6 and 7 (vigor 2023-10-07). The municipality or the taxpayer must communicate
the final decision within 60 days. Communicated later, tax is due for the time elapsed meanwhile (first and last day), plus
compensatory interest under CIMI 117; in time, nothing is due under this rule (`none`). -/
def consequenciaAtraso (decisao comunicacao : Date) : Option (Date × Date) :=
  if comunicacao ≤ decisao.addDays 60 then none else some (decisao, comunicacao)

/-! ## CIMI 13 — registration -/

/-- Source: DL 287/2003 [anexo] art. 13 n.º 1 (vigor 2023-10-07). The events that oblige the taxpayer to file a
declaration, named by their alíneas; i) is revoked. -/
inductive Facto
  /-- a) something comes to be regarded as a prédio -/ | a
  /-- b) an event that may change the classification -/ | b
  /-- c) change of the boundaries -/ | c
  /-- d) end of works that may change the tax value -/ | d
  /-- e) change of crops -/ | e
  /-- f) learning that the prédio is not registered -/ | f
  /-- g) an event that ends an exemption -/ | g
  /-- h) a general update of the registers is ordered -/ | h
  /-- j) the event of CIMI 11-B n.º 3 (use other than housing) -/ | j
  /-- l) surface right: start of the building or end of the plantation -/ | l
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 13 n.ºs 1 and 5 (vigor 2023-10-07). Days to file the declaration, from the event: 60,
but 30 in case g). -/
def diasDeclaracao : Facto → Nat
  | .g => 30
  | _ => 60

/-- Source: DL 287/2003 [anexo] art. 13 n.º 2 (vigor 2023-10-07). Day from which the period of f) runs for the acquirer of an
unregistered prédio: the transfer or the start of possession, unless another day of knowledge is proved. -/
def conhecimentoOmissao (transmissaoOuPosse : Date) (provaEmContrario : Option Date) : Date :=
  provaEmContrario.getD transmissaoOuPosse

/-- Source: DL 287/2003 [anexo] art. 13 n.ºs 1, 5 and 6 (vigor 2023-10-07). Whether the duty was met: a declaration delivered
within the period and, when the elements of CIMI 37 n.ºs 2 and 3 have to be attached, accompanied by them (otherwise it
counts as not delivered). -/
def declaracaoCumprida (facto : Facto) (ocorrencia : Date) (entrega : Option Date) (exigeElementos acompanhada : Bool) : Bool :=
  match entrega with
  | some d => decide (d ≤ ocorrencia.addDays (diasDeclaracao facto)) && (!exigeElementos || acompanhada)
  | none => false

/-- The situations in which the tax authority acts on its own motion. -/
inductive Oficioso
  /-- a) registration or update -/ | inscricao (declaracaoCumprida : Bool)
  /-- b) -/ | valor (novaAvaliacao determinadoPorLei : Bool)
  /-- c) -/ | titular (mudanca conhecimento : Bool)
  /-- d) -/ | demolicao (informacaoDoTermo : Bool)
  /-- e) -/ | valorDefinitivo (determinado : Bool)
  /-- f) -/ | comunicacaoMunicipio (artigo6n3b : Bool)

/-- Source: DL 287/2003 [anexo] art. 13 n.º 3 (vigor 2023-10-07). Whether the director-general registers, updates or removes
the prédio on his own motion. -/
def atuaOficiosamente : Oficioso → Bool
  | .inscricao cumprida => !cumprida
  | .valor nova lei => nova || lei
  | .titular mudou sabe => mudou && sabe
  | .demolicao info => info
  | .valorDefinitivo det => det
  | .comunicacaoMunicipio com => com

/-! ## CIMI 13-A — information in the register -/

inductive BaseLiquidacao
  | comunhao | matriz
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 13-A n.ºs 2 to 4 (vigor 2018-01-01). Holders on which the tax of the year `ano` is
assessed for married taxpayers whose register does not show the jointly owned prédios: the joint ownership if they
communicate the prédios by 15 February of that year, the register as it stands otherwise. -/
def baseTitularidade (ano : Nat) (matrizRefleteComunhao : Bool) (comunicacao : Option Date) : BaseLiquidacao :=
  if matrizRefleteComunhao then .matriz
  else match comunicacao with
    | some d => if d ≤ ⟨ano, 2, 15⟩ then .comunhao else .matriz
    | none => .matriz

/-- Source: DL 287/2003 [anexo] art. 13-A n.º 3 (vigor 2018-01-01). Day from which the update of the register has effect. -/
def efeitoAtualizacao (ano : Nat) : Date := ⟨ano, 1, 1⟩

/-! ## CIMI 25 — farming costs -/

/-- Source: DL 287/2003 [anexo] art. 25 e) (vigor 1900-01-01). Transport to market: to the nearest markets, and only for
products that by local custom can be sold only there. -/
def despesaTransporte (soNegociavelNoMercado : Bool) (custoAteMercadoMaisProximo : Int) : Int :=
  if soNegociavelNoMercado then custoAteMercadoMaisProximo else 0

/-- Source: DL 287/2003 [anexo] art. 25 f) (vigor 1900-01-01). Cost of first establishing a plantation: the cost of planting
plus the losses of the years before the first year with a profit. All amounts are already carried to that year. -/
def primeiroEstabelecimento (custoPlantacao : Int) (saldos : List Int) : Int :=
  custoPlantacao - (saldos.takeWhile (fun s => decide (s ≤ 0))).sum

/-- Source: DL 287/2003 [anexo] art. 25 f) (vigor 1900-01-01). The two ways to compute the renewal of plantations: from the
average number of plants to renew each year, or as the annuity of the cost of first establishment (`anuidade`, a function
left to financial practice). -/
inductive Reintegracao
  | plantasPorAno (numeroMedio : Nat) (custoPorPlanta : Int)
  | anuidade (anuidade : Int → Int) (custoPlantacao : Int) (saldos : List Int)

/-- Source: DL 287/2003 [anexo] art. 25 f) (vigor 1900-01-01). Yearly cost of renewing the plantations. -/
def despesaReintegracao : Reintegracao → Int
  | .plantasPorAno n custo => n * custo
  | .anuidade emAnuidades custo saldos => emAnuidades (primeiroEstabelecimento custo saldos)

/-- Source: DL 287/2003 [anexo] art. 25 i) (vigor 1900-01-01). General costs, in units of 10⁻⁵ cent: a percentage of the
total of the other costs, set by local custom; `none` if the percentage is above 8 %. -/
def despesasGerais (restantes : Int) (percentagem : Int) : Option Int :=
  if 0 ≤ percentagem ∧ percentagem ≤ 8000 then some (restantes * percentagem) else none

/-- Source: DL 287/2003 [anexo] art. 25 j) (vigor 1900-01-01). Interest rate on the working capital: 12-month EURIBOR raised
by 30 %, in hundredths of a milli-percent. -/
def taxaJuroExploracao (euribor12m : Int) : Int := euribor12m * 130

/-- Source: DL 287/2003 [anexo] art. 25 b), d) to j) (vigor 1900-01-01). Farming costs of a crop, in units of
10⁻⁷ cent. `cultura` are the usual costs of alínea b) (insurance included), `conservacaoGeneros` those of storage and
treatment (d), `construcoes` the share of farm buildings charged to each crop that needs them (h), `melhoramentos` the upkeep
of land improvements (g). -/
def encargosExploracao (cultura conservacaoGeneros construcoes melhoramentos transporte : Int) (soNegociavelNoMercado : Bool)
    (r : Reintegracao) (percentagemGerais : Int) (capital : Int) (euribor12m : Int) : Option Int :=
  let restantes := cultura + conservacaoGeneros + construcoes + melhoramentos +
    despesaTransporte soNegociavelNoMercado transporte + despesaReintegracao r
  (despesasGerais restantes percentagemGerais).map fun g =>
    restantes * 10000000 + g * 100 + capital * taxaJuroExploracao euribor12m

/-- FINDING. The rate "majorada em 30%" is lower than the EURIBOR itself exactly when the EURIBOR is negative. -/
theorem majoracao_reduz_iff (e : Int) : taxaJuroExploracao e < 100 * e ↔ e < 0 := by
  simp only [taxaJuroExploracao]; omega

/-! ## CIMI 26 — prices -/

/-- Source: DL 287/2003 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Three times the price (or wage) used in the tariffs: the
sum of the three years left out of the last five once the years with the highest and the lowest price are excluded. The
yearly price is the current one in the period of most sales for products (n.º 2) and the one at the normal time of use for
seeds, fertilisers, animals and machines (n.º 3); wages take account of the kind and season of the work (n.º 4). -/
def precoMedio3 (a b c d e : Int) : Int :=
  a + b + c + d + e - max a (max b (max c (max d e))) - min a (min b (min c (min d e)))

/-- A year with an exceptional price has a limited effect: once it is the highest of the five, how high it is does not
matter. -/
theorem precoMedio_ano_excecional (a b c d e e' : Int) (h : max a (max b (max c d)) ≤ e) (h' : e ≤ e') :
    precoMedio3 a b c d e = precoMedio3 a b c d e' := by
  have h1 : max a (max b (max c (max d e))) = e := by omega
  have h2 : max a (max b (max c (max d e'))) = e' := by omega
  have h3 : min d e = d := by omega
  have h4 : min d e' = d := by omega
  simp only [precoMedio3, h1, h2, h3, h4]; omega

/-! ## CIMI 52 and 54 — municipal valuation board (JAM) -/

/-- Vogais indicated by outside bodies (CIMI 50 n.º 1): c) one by the Ministry of Agriculture, d) two by the farmers'
organisations. -/
inductive Vogal
  | ministerioAgricultura | agricultores
  deriving DecidableEq

inductive Designacao
  | pelaEntidade
  /-- The period is still running. -/
  | aguarda
  /-- The president appoints farmers of the municipality. -/
  | peloPresidente
  /-- The period has ended and the article gives no substitute. -/
  | semRegra
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Head of the tax office who asks for the designations: of the
only one, or of office 1 if the municipality has several. `none`: the only office. -/
def servicoSolicitante (numeroServicos : Nat) : Option Nat := if 1 < numeroServicos then some 1 else none

/-- Source: DL 287/2003 [anexo] art. 52 n.ºs 1 and 2 (vigor 1900-01-01). Who designates a vogal: the body asked, within 20
days of the request; after that, for the farmers' vogais only, the president of the JAM. -/
def designacao (v : Vogal) (solicitacao : Date) (designadoEm : Option Date) (hoje : Date) : Designacao :=
  let fim := solicitacao.addDays 20
  let emPrazo := match designadoEm with | some d => decide (d ≤ fim) | none => false
  if emPrazo then .pelaEntidade
  else if hoje ≤ fim then .aguarda
  else match v with
    | .agricultores => .peloPresidente
    | .ministerioAgricultura => if designadoEm.isSome then .pelaEntidade else .semRegra

/-- Number of members of the JAM: CIMI 50 n.º 1 a) to d), 1 + 1 + 1 + 2. -/
def membrosJAM : Nat := 5

/-- Source: DL 287/2003 [anexo] art. 54 n.º 1 (vigor 1900-01-01). The JAM can meet with the majority of its members. -/
def podeReunir (presentes : Nat) : Bool := decide (membrosJAM < 2 * presentes)

inductive MembroJAM
  | presidente | secretario | vogalMinisterio | vogalAgricultor1 | vogalAgricultor2
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Who presides: the president or, in his absence, the vogal
designated by the Ministry of Agriculture. `none` if both are absent: the article does not go further. -/
def quemPreside (presente : MembroJAM → Bool) : Option MembroJAM :=
  if presente .presidente then some .presidente
  else if presente .vogalMinisterio then some .vogalMinisterio else none

/-- Source: DL 287/2003 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Who acts as secretary: the secretary or, in his absence, a
member of the JAM chosen by the president. -/
def quemSecretaria (presente : MembroJAM → Bool) (escolhaDoPresidente : MembroJAM) : MembroJAM :=
  if presente .secretario then .secretario else escolhaDoPresidente

/-- Source: DL 287/2003 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Decisions by majority; in a tie the president has the
casting vote. -/
def aprovado (favor contra : Nat) (presidenteFavor : Bool) : Bool :=
  decide (contra < favor) || (favor == contra && presidenteFavor)

/-- If everyone present votes and the quorum is met, an approval takes at least two of the five votes, and two are enough
(quorum of three; or four present and a tie broken by the president). -/
theorem aprovacao_minima :
    (∀ f c p, podeReunir (f + c) = true → aprovado f c p = true → 2 ≤ f) ∧
    podeReunir (2 + 1) = true ∧ aprovado 2 1 false = true ∧ podeReunir (2 + 2) = true ∧ aprovado 2 2 true = true := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro f c p h1 h2
  simp [podeReunir, membrosJAM, aprovado] at h1 h2
  omega

/-! ## CIMI 62 — powers of the CNAPU -/

/-- Source: DL 287/2003 [anexo] art. 62 n.º 1 (vigor 2016-03-31). The tasks of the CNAPU, by alínea. -/
inductive CompetenciaCNAPU
  /-- a) minimum and maximum location coefficients by municipality -/ | a
  /-- b) zoning, location coefficients, percentages of CIMI 45 n.º 2 and their areas, increases for single-family houses -/ | b
  /-- c) guidelines on quality, exceptional location, poor conservation, relative location and operability -/ | c
  /-- d) average cost of building per square metre -/ | d
  /-- e) measures to improve the valuation operations -/ | e
  /-- f) lists of independent experts, and their designation for second valuations -/ | f
  /-- g) list of prédios of CIMI 38 n.º 4 -/ | g
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 62 n.ºs 1 and 2 (vigor 2016-03-31). How often, in years, a proposal is made: every 3
years in a) and b), or every year for developments in areas whose zoning is not yet approved or is out of date; every year in
d). `none`: no periodicity is set. -/
def periodicidade (zonamentoEmFaltaOuDesatualizado : Bool) : CompetenciaCNAPU → Option Nat
  | .a | .b => some (if zonamentoEmFaltaOuDesatualizado then 1 else 3)
  | .d => some 1
  | _ => none

/-- Source: DL 287/2003 [anexo] art. 62 n.º 1 a), b), d) (vigor 2016-03-31). Last day, in the year `ano`, to present the
proposal, and the first and last year in which it is to apply: 31 October and the next three years in a) and b); 30 November
and the next year in d). -/
def prazoEVigencia (ano : Nat) : CompetenciaCNAPU → Option (Date × Nat × Nat)
  | .a | .b => some (⟨ano, 10, 31⟩, ano + 1, ano + 3)
  | .d => some (⟨ano, 11, 30⟩, ano + 1, ano + 1)
  | _ => none

/-- Source: DL 287/2003 [anexo] art. 62 n.º 3 (vigor 2016-03-31). Proposals approved by portaria of the Minister of Finance:
those of a) to d), including the yearly ones of n.º 2. -/
def aprovadaPorPortaria : CompetenciaCNAPU → Bool
  | .a | .b | .c | .d => true
  | _ => false

/-- The cycles fit together: a proposal made one period after another starts to apply the year after the first one ends. -/
theorem ciclos_sem_lacuna (ano : Nat) (x : CompetenciaCNAPU) :
    ∀ n ∈ periodicidade false x, ∀ v ∈ prazoEVigencia ano x, ∀ w ∈ prazoEVigencia (ano + n) x, w.2.1 = v.2.2 + 1 := by
  cases x <;> simp [periodicidade, prazoEVigencia]

end Law.Acts.DL_287_2003.P001
