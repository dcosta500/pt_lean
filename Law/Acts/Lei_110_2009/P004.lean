import Law.Common
import Law.SegSocial.Rates

/-!
# Código dos Regimes Contributivos (Lei 110/2009, anexo): closed groups and transitional adjustments

## Articles formalized
273 (closed groups and their rates), 274 (teachers and military enrolled until 2005), 275 (who may stay in the
self-employed scheme), 277 (phasing-in of ten kinds of pay into the contribution base), 278 (base of domestic
workers), 281 (year-by-year rates), 283-A (which benefits count high self-employed income of an employee).

## Modelling choices and readings
* Rates are in milli-percent and money in cents (`Law.Common`). A percentage of an amount is kept exact, in units of
  10⁻⁵ cent. The IAS is a parameter.
* **Years of art. 277 to 281.** The text still says 2010, 2011, …, but art. 6 n.º 2 of the approving law makes 2011
  "o primeiro ano de referência … adaptando-se consecutivamente aos anos seguintes". So the line written for year Y
  applies in calendar year Y + 1 (`anoReferencia`). `leitura_literal_dos_anos` compares this with the years as written.
* After the last listed year the permanent rate applies. It is taken from the text of arts. 79, 112, 127 and 184 in the
  DB, through `Law.SegSocial.Rates` where a named row exists. Later changes of those articles are not followed.
* Art. 281 n.º 1 also names art. 168 n.º 4, but its alínea f) is revoked (Lei 55-A/2010, art. 71), so that rate has no
  transitional table here.
* Art. 273: membership facts (being covered by the decree each alínea names, the situation existing when the Code came
  into force) are inputs. Alínea e) sends to DL 464/1999 "para o ano de 2010"; that fixed year is not moved, because
  art. 6 n.º 2 covers only arts. 277 to 281. The brackets ("escalões") of alínea e) no longer exist in the scheme of
  the self-employed, but DR 6/2018, art. 5 (decreto) reads them as the conventional remuneration that corresponded to
  them, so the old bracket number stays the input. The rates of alínea e), second part, and of alínea i) are put
  wholly on the insured person, who is self-employed; the article gives no split.
* Art. 275 b): "estivessem abrangidos pelo despacho n.º 9/82 … até à data da sua revogação" is read as having been
  covered until DL 328/1993 revoked the despacho and kept in the scheme since by its art. 73.
* Art. 277: the amount is the part that art. 46 itself brings into the base. Alíneas r), x) and aa) only come into
  force when regulated (approving law, art. 6 n.º 3), so the date of the regulation is an input.
* Art. 283-A: "nos termos da alínea a) do artigo 157.º" is today n.º 1 a). Only its conditions i) to iii) are meant,
  since its income condition (below 4 × IAS) is the opposite of the one in art. 283-A.

## Findings
* Art. 281 n.º 1 e) iii): "19,3 % cabendo respectivamente 11,7 % e 7,7 %", but 11,7 + 7,7 = 19,4. It is the only line
  of the article whose parts do not add up (`art281_unica_soma_errada`). With 7,6 % the line adds up and the worker's
  part rises by one point both in this line and in the next (`art281_e_iii_correcao`). As written, the two parts charge
  0,1 % of the base more than the total rate (`art281_e_iii_excesso`). It applied in calendar year 2013.
* Art. 283-A speaks only of income "apurado trimestralmente", while arts. 157 n.º 1 a) and 163 n.º 4, since Lei
  71/2018, say "trimestral ou anualmente". With the same income of 4 × IAS or more and the same employment, pay
  assessed quarterly counts only for invalidity, old age and death, and pay assessed annually (organised accounts)
  counts for every benefit (`art283A_lacuna_apuramento_anual`). Depends on reading "trimestralmente" literally.

## Other consequences worth knowing
* Pre-retirement under DL 261/1991: the total rate falls from 21,6 % to 10 % at 37 years (`preReforma_degrau`).
* Alíneas r), x) and aa) of art. 46: if regulated after 2012, they enter at 100 % at once (`regulamentacao_tardia`).
* Domestic workers in 2011: art. 278 lowers only the monthly base, not the daily formula IAS/30 of art. 119, so 26 to
  29 days credited in a month gave a larger base than the whole month (`domestico_mes_incompleto`). Depends on the
  daily value not being adjusted as well, and on days being credited out of 30.

## Left out
The content of the regimes kept by arts. 273 n.º 1 f) and n.º 3 and 274 (other acts), and the revoked alíneas and
paragraphs.
-/

namespace Law.Acts.Lei_110_2009.P004

open Law.SegSocial.Rates (Ev r79 r112 r127_1 r127_2)

/-- Source: Lei 110/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Entry into force of the Code. -/
def entradaEmVigor : Date := ⟨2011, 1, 1⟩

/-- Source: Lei 110/2009 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The year written in arts. 277 to 281 that governs
a date: 2011 takes the place of 2010, and so on. -/
def anoReferencia (d : Date) : Nat := d.y - 1

/-- A total rate and its two parts, as stated (not assumed to add up). -/
structure Taxa where
  global : Rate
  empregador : Rate
  trabalhador : Rate
  deriving DecidableEq, Repr

/-! ## Art. 273 — closed groups -/

/-- The groups of art. 273 still in the text, with the facts on which the rate depends. -/
inductive Grupo
  /-- n.º 1 a): teachers of private and cooperative schools covered by DL 321/88, 179/90, 327/85 and 109/93. -/
  | docentesParticular (contrato : Date)
  /-- n.º 1 b): teachers not covered by the CGA under despacho 132/SESS/89. -/
  | docentesDespacho132 (contrato : Date)
  /-- n.º 1 c): foreign teachers who opted out of the CGA under DN 61/97. -/
  | docentesEstrangeiros (contrato : Date)
  /-- n.º 1 e), first part: farm workers of Madeira covered by DL 464/99. -/
  | agricolasDL464 (diferenciado : Bool)
  /-- n.º 1 e), second part: workers covered by DL 40/2001, with the bracket chosen. -/
  | abrangidosDL40_2001 (escalao : Nat)
  /-- n.º 1 f): workers and producers covered by DLR 18/84/A. -/
  | abrangidosDLR18_84_A
  /-- n.º 1 g) and h): pre-retired workers covered by DL 261/91, with the contribution career in months. -/
  | preReformaDL261 (mesesCarreira : Nat)
  /-- n.º 1 i): self-employed notaries who kept the civil-service protection (DL 26/2004). -/
  | notarios
  /-- n.º 1 j): notarial officers who kept the civil-service protection (DL 26/2004). -/
  | oficiaisNotariado
  /-- n.º 2: farm workers covered by DL 401/86 and DReg 75/86. -/
  | agricolasDL401 (diferenciado : Bool)
  /-- n.º 3: workers covered by DLR 12/93/M and Portaria 780/73. -/
  | abrangidosDLR12_93_M
  deriving DecidableEq

/-- What art. 273 gives a person. -/
inductive Regime273
  /-- A rate stated by the article or by the decree it names. -/
  | taxa (t : Taxa)
  /-- The earlier regime goes on; the article states no rate. -/
  | regimeAnterior
  /-- Outside the closed group. -/
  | foraDoGrupo
  deriving DecidableEq

/-- Source: Lei 110/2009 [anexo] art. 273 n.º 1 a), b), c) (vigor 2012-01-01). Last day on which a teacher could be
hired and still belong to the closed group. -/
def limiteContratoDocentes : Date := ⟨2005, 12, 31⟩

/-- Source: DL 464/1999 [decreto] art. 2 n.ºs 2 and 3 (vigor 1999-11-05). Rates for the year 2010, skilled
("diferenciados") and unskilled farm workers of Madeira. -/
def taxaDL464Ano2010 (diferenciado : Bool) : Taxa :=
  if diferenciado then ⟨29000, 20500, 8500⟩ else ⟨25000, 18100, 6900⟩

/-- Source: DL 199/1999 [decreto] art. 33 (vigor 1999-06-08). Rates of skilled and unskilled farm workers. -/
def taxaDL199 (diferenciado : Bool) : Taxa :=
  if diferenciado then ⟨32500, 23000, 9500⟩ else ⟨29000, 21000, 8000⟩

/-- Source: Lei 110/2009 [anexo] art. 273 n.ºs 1 to 3 (vigor 2012-01-01). Regime of each closed group.
`existenteNaEntradaEmVigor`: the person was already in the situation when the Code came into force. -/
def regime273 (existenteNaEntradaEmVigor : Bool) (g : Grupo) : Regime273 :=
  if !existenteNaEntradaEmVigor then .foraDoGrupo else
  match g with
  | .docentesParticular c =>
      if c ≤ limiteContratoDocentes then .taxa ⟨7800, 7800, 0⟩ else .foraDoGrupo
  | .docentesDespacho132 c =>
      if c ≤ limiteContratoDocentes then .taxa ⟨29000, 21000, 8000⟩ else .foraDoGrupo
  | .docentesEstrangeiros c =>
      if c ≤ limiteContratoDocentes then .taxa ⟨7800, 7800, 0⟩ else .foraDoGrupo
  | .agricolasDL464 dif => .taxa (taxaDL464Ano2010 dif)
  | .abrangidosDL40_2001 e =>
      if e = 1 then .taxa ⟨8000, 0, 8000⟩
      else if 2 ≤ e ∧ e ≤ 5 then .taxa ⟨15000, 0, 15000⟩
      else .foraDoGrupo
  | .abrangidosDLR18_84_A => .regimeAnterior
  | .preReformaDL261 m =>
      if 37 * 12 ≤ m then .taxa ⟨10000, 7000, 3000⟩ else .taxa ⟨21600, 14600, 7000⟩
  | .notarios => .taxa ⟨2700, 0, 2700⟩
  | .oficiaisNotariado => .taxa ⟨7800, 6800, 1000⟩
  | .agricolasDL401 dif => .taxa (taxaDL199 dif)
  | .abrangidosDLR12_93_M => .regimeAnterior

/-- In every group of art. 273 the two parts add up to the total rate. -/
theorem art273_somas_certas (ex : Bool) (g : Grupo) (t : Taxa) (h : regime273 ex g = .taxa t) :
    t.empregador + t.trabalhador = t.global := by
  unfold regime273 at h
  split at h
  · cases h
  · split at h
    all_goals first
      | (cases h; done)
      | (cases h; rfl)
      | (simp only [taxaDL464Ano2010, taxaDL199] at h
         repeat' split at h
         all_goals cases h
         all_goals rfl)
      | (repeat' split at h
         all_goals cases h
         all_goals rfl)

/-- The month in which the career reaches 37 years, the total rate on the same pre-retirement pay falls by 11,6 points:
7,6 for the employer and 4 for the worker. -/
theorem preReforma_degrau (m : Nat) :
    (m < 444 → regime273 true (.preReformaDL261 m) = .taxa ⟨21600, 14600, 7000⟩) ∧
    (444 ≤ m → regime273 true (.preReformaDL261 m) = .taxa ⟨21600 - 11600, 14600 - 7600, 7000 - 4000⟩) := by
  constructor <;> intro h
  · have : ¬ 37 * 12 ≤ m := by omega
    simp [regime273]; omega
  · have : 37 * 12 ≤ m := by omega
    simp [regime273]; omega

/-! ## Art. 274 — transitional regimes -/

/-- The two groups of art. 274 n.º 1. -/
inductive Grupo274
  /-- a): teachers covered by DL 67/2000. -/
  | docentesDL67_2000
  /-- b): military on voluntary or contract service covered by DL 320-A/2000. -/
  | militaresDL320A_2000
  deriving DecidableEq

/-- Source: Lei 110/2009 [anexo] art. 274 n.º 1 (vigor 2011-01-01). Rate on date `d` of a person enrolled on
`enquadramento`. The regime is kept, as a closed group for those enrolled by 31 December 2005, until the regulation of
art. 29 of Lei 4/2009 comes into force (`regulamentacao`, `none` while there is none). The employer pays all. -/
def taxa274 (g : Grupo274) (enquadramento : Date) (regulamentacao : Option Date) (d : Date) : Option Taxa :=
  if entradaEmVigor ≤ d ∧ enquadramento ≤ ⟨2005, 12, 31⟩ ∧ (∀ r ∈ regulamentacao, d < r) then
    match g with
    | .docentesDL67_2000 => some ⟨4900, 4900, 0⟩
    | .militaresDL320A_2000 => some ⟨3000, 3000, 0⟩
  else none

/-! ## Art. 275 — who may stay in the self-employed scheme -/

/-- A member of the company of art. 275 b), by relation to its former sole traders. -/
inductive Socio
  | antigoComerciante
  | conjuge
  /-- Relative by blood or marriage in the direct line, of any degree. -/
  | linhaRecta
  /-- Relative by blood or marriage in the collateral line. -/
  | linhaColateral (grau : Nat)
  | outro
  deriving DecidableEq

/-- Who may be a member of the company without spoiling it. -/
def socioAdmitido : Socio → Bool
  | .antigoComerciante | .conjuge | .linhaRecta => true
  | .linhaColateral g => decide (g ≤ 2)
  | .outro => false

/-- Source: Lei 110/2009 [anexo] art. 275 b) (vigor 1900-01-01). Company made up only of former sole traders, or of
these and their spouses and relatives; there must be at least one former trader. -/
def sociedadeDeComerciantes (socios : List Socio) : Bool :=
  socios.contains .antigoComerciante && socios.all socioAdmitido

/-- Persons named by art. 275. Facts refer to the date on which the Code came into force. -/
inductive Pessoa275
  /-- a) -/
  | advogadoOuSolicitador (facultativamenteEnquadrado : Bool)
  /-- b): covered by despacho 9/82 until DL 328/93 revoked it (see the header for the reading). -/
  | gerente (socios : List Socio) (abrangidoDespacho9_82AteRevogacao : Bool)
  /-- c): member of a production or services cooperative covered by art. 10 n.º 2 of DL 328/93. -/
  | cooperador (abrangidoArt10n2DL328 : Bool)

/-- Source: Lei 110/2009 [anexo] art. 275 (vigor 1900-01-01). Whether the person may ("podem") stay in the scheme of the
self-employed. -/
def podeManterIndependente : Pessoa275 → Bool
  | .advogadoOuSolicitador f => f
  | .gerente s a => sociedadeDeComerciantes s && a
  | .cooperador c => c

/-! ## Art. 277 — phasing-in of the contribution base -/

/-- The alíneas of art. 46 n.º 2 listed by art. 277. -/
inductive Alinea46
  | n | p | q | r | s | t | v | x | z | aa
  deriving DecidableEq

/-- Source: Lei 110/2009 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Whether the alínea is in force on `d`: r), x) and
aa) wait for their regulation, the others start with the Code. -/
def alineaEmVigor (a : Alinea46) (regulamentacao : Option Date) (d : Date) : Bool :=
  decide (entradaEmVigor ≤ d) &&
  match a with
  | .r | .x | .aa => regulamentacao.any fun t => decide (t ≤ d)
  | _ => true

/-- Source: Lei 110/2009 [anexo] art. 277 a), b), c) (vigor 1900-01-01). Share of the value brought into the base, by
reference year: 33 %, 66 %, then 100 %. -/
def percentagem277 (anoRef : Nat) : Rate :=
  if anoRef ≤ 2010 then 33000 else if anoRef = 2011 then 66000 else 100000

/-- Source: Lei 110/2009 [anexo] art. 277 (vigor 1900-01-01). Amount brought into the contribution base on date `d`, in
units of 10⁻⁵ cent. `valor` is what art. 46 itself counts of the payment ("nos termos aí previstos"). -/
def baseIntegrada (a : Alinea46) (regulamentacao : Option Date) (d : Date) (valor : Cents) : Int :=
  if alineaEmVigor a regulamentacao d then scaled valor (percentagem277 (anoReferencia d)) else 0

/-- With the one-year shift, an alínea that needs no regulation counts for 33 % in 2011, 66 % in 2012 and in full
from 2013. -/
theorem integracao_por_ano (a : Alinea46) (ha : a ≠ .r ∧ a ≠ .x ∧ a ≠ .aa) (reg : Option Date) (v : Cents) (d : Date) :
    (d.y = 2011 → entradaEmVigor ≤ d → baseIntegrada a reg d v = v * 33000) ∧
    (d.y = 2012 → entradaEmVigor ≤ d → baseIntegrada a reg d v = v * 66000) ∧
    (2013 ≤ d.y → entradaEmVigor ≤ d → baseIntegrada a reg d v = v * 100000) := by
  have hv : entradaEmVigor ≤ d → alineaEmVigor a reg d = true := by
    intro h
    unfold alineaEmVigor
    rw [decide_eq_true h]
    obtain ⟨h1, h2, h3⟩ := ha
    cases a <;> first | exact absurd rfl h1 | exact absurd rfl h2 | exact absurd rfl h3 | rfl
  refine ⟨?_, ?_, ?_⟩ <;> intro hy h <;>
    simp only [baseIntegrada, hv h, if_true, scaled, percentagem277, anoReferencia]
  · simp [hy]
  · simp [hy]
  · have h1 : ¬ d.y - 1 ≤ 2010 := by omega
    have h2 : ¬ d.y - 1 = 2011 := by omega
    simp [h1, h2]

/-- Alíneas r), x) and aa) count for nothing while they are not regulated, whatever the year. -/
theorem sem_regulamentacao (a : Alinea46) (ha : a = .r ∨ a = .x ∨ a = .aa) (d : Date) (v : Cents) :
    baseIntegrada a none d v = 0 := by
  have h : alineaEmVigor a none d = false := by
    unfold alineaEmVigor
    rcases ha with rfl | rfl | rfl <;> exact Bool.and_false _
  rw [baseIntegrada, h]; rfl

/-- If alínea r), x) or aa) is regulated from 2013 on, the payment passes from 0 to 100 % of its value on that day: the
33 % and 66 % steps of art. 277 never reach it. -/
theorem regulamentacao_tardia (a : Alinea46) (ha : a = .r ∨ a = .x ∨ a = .aa) (t d : Date) (v : Cents)
    (ht : 2013 ≤ t.y) (hm : d.m ≤ 12) (hd : d.d ≤ 31) :
    baseIntegrada a (some t) d v = if t ≤ d then v * 100000 else 0 := by
  have hv : alineaEmVigor a (some t) d = (decide (entradaEmVigor ≤ d) && decide (t ≤ d)) := by
    unfold alineaEmVigor
    rcases ha with rfl | rfl | rfl <;> rfl
  by_cases h : t ≤ d
  · have hk : t.key ≤ d.key := h
    simp only [Date.key] at hk
    have hy : 2013 ≤ d.y := by omega
    have he : entradaEmVigor ≤ d := by
      show Date.key entradaEmVigor ≤ d.key
      simp only [Date.key, entradaEmVigor]; omega
    have h1 : ¬ d.y - 1 ≤ 2010 := by omega
    have h2 : ¬ d.y - 1 = 2011 := by omega
    rw [baseIntegrada, hv, decide_eq_true he, decide_eq_true h]
    simp only [Bool.and_self, if_true, scaled, percentagem277, anoReferencia, h1, h2, if_false, if_pos h]
  · rw [baseIntegrada, hv, decide_eq_false h, Bool.and_false, if_neg h]; rfl

/-! ## Art. 278 — domestic workers -/

/-- Source: Lei 110/2009 [anexo] art. 278 n.ºs 1 and 2 (vigor 1900-01-01). Monthly base of art. 120 n.º 1 on date `d`, in
units of 10⁻⁵ cent: 85 % of the IAS in the first reference year, one IAS from 1 January of the next. `none` before
the Code, and for workers outside art. 120 n.º 1: not hired by the month on full time, or with a written agreement to
use the real pay (art. 120 n.º 2). -/
def baseDomestico (mensalTempoCompleto acordoRemuneracaoEfectiva : Bool) (ias : Cents) (d : Date) : Option Int :=
  if mensalTempoCompleto && !acordoRemuneracaoEfectiva && decide (entradaEmVigor ≤ d) then
    some (scaled ias (if anoReferencia d ≤ 2010 then 85000 else 100000))
  else none

/-- Source: Lei 110/2009 [anexo] art. 120 n.ºs 3 and 4 (vigor 1900-01-01). Thirty times the base of an incomplete month
with `dias` days credited at IAS/30 (art. 119 n.º 2), in units of 10⁻⁵ cent; the factor 30 avoids the division. -/
def baseMesIncompleto30 (ias : Cents) (dias : Int) : Int := ias * (100000 * dias)

/-- During 2011 an incomplete month gives a larger base than the whole month exactly from 26 credited days. -/
theorem domestico_mes_incompleto (ias : Int) (hias : 0 < ias) (dias : Int) (d : Date) (hy : d.y = 2011)
    (he : entradaEmVigor ≤ d) :
    ∃ b, baseDomestico true false ias d = some b ∧ (30 * b < baseMesIncompleto30 ias dias ↔ 26 ≤ dias) := by
  refine ⟨ias * 85000, ?_, ?_⟩
  · simp [baseDomestico, he, scaled, anoReferencia, hy]
  · have e : 30 * (ias * 85000) = ias * 2550000 := by omega
    rw [e, baseMesIncompleto30, Int.mul_lt_mul_left hias]
    omega

/-- From 2012 an incomplete month (at most 30 days) never gives more than the whole month. -/
theorem domestico_sem_inversao (ias : Int) (hias : 0 < ias) (dias : Int) (h30 : dias ≤ 30) (d : Date)
    (hy : 2012 ≤ d.y) (he : entradaEmVigor ≤ d) :
    ∃ b, baseDomestico true false ias d = some b ∧ baseMesIncompleto30 ias dias ≤ 30 * b := by
  refine ⟨ias * 100000, ?_, ?_⟩
  · have h1 : ¬ d.y - 1 ≤ 2010 := by omega
    simp [baseDomestico, he, scaled, anoReferencia, h1]
  · have e : 30 * (ias * 100000) = ias * 3000000 := by omega
    rw [e, baseMesIncompleto30]
    exact Int.mul_le_mul_of_nonneg_left (by omega) (by omega)

/-! ## Art. 281 — year-by-year rates -/

/-- The groups with a table in art. 281 n.º 1. -/
inductive Categoria
  /-- a) professional sportspeople (art. 79) -/
  | desportistas
  /-- b) workers of private social-solidarity institutions (art. 112) -/
  | ipss
  /-- c) workers of the other non-profit bodies (art. 112) -/
  | outrasSemFinsLucrativos
  /-- d) members of churches and religious bodies, art. 127 n.º 1 -/
  | religiosos1
  /-- e) members of churches and religious bodies, art. 127 n.º 2 -/
  | religiosos2
  /-- g) voluntary social insurance, art. 184 n.º 1 -/
  | voluntario1
  /-- h) voluntary social insurance, art. 184 n.º 2 -/
  | voluntario2
  /-- i) and j) voluntary social insurance, art. 184 n.º 3; volunteer firefighters have their own table -/
  | voluntario3 (bombeiroVoluntario : Bool)
  deriving DecidableEq

/-- A line of the article: total rate and, for employees, the employer's and the worker's part. The voluntary insured
person pays the whole rate. -/
structure Linha where
  global : Rate
  partes : Option (Rate × Rate)
  deriving DecidableEq, Repr

/-- A line with split: total, employer, worker. -/
def repartida (g e t : Rate) : Linha := ⟨g, some (e, t)⟩
/-- A line of the voluntary scheme. -/
def simples (g : Rate) : Linha := ⟨g, none⟩

/-- Source: Lei 110/2009 [anexo] art. 281 n.º 1 a) to e), g) to j) (vigor 2011-01-01). The tables as written, with the
years as written. -/
def tabela : Categoria → List (Nat × Linha)
  | .desportistas =>
      [(2010, repartida 29500 18500 11000), (2011, repartida 30500 19500 11000), (2012, repartida 31500 20500 11000),
       (2013, repartida 32500 21500 11000), (2014, repartida 33300 22300 11000)]
  | .ipss =>
      [(2010, repartida 31000 20000 11000), (2011, repartida 31400 20400 11000), (2012, repartida 31800 20800 11000),
       (2013, repartida 32200 21200 11000), (2014, repartida 32600 21600 11000), (2015, repartida 33000 22000 11000),
       (2016, repartida 33300 22300 11000)]
  | .outrasSemFinsLucrativos =>
      [(2010, repartida 32000 21000 11000), (2011, repartida 32400 21400 11000), (2012, repartida 32800 21800 11000),
       (2013, repartida 33300 22300 11000)]
  | .religiosos1 =>
      [(2010, repartida 14000 9000 5000), (2011, repartida 16000 10000 6000), (2012, repartida 18000 11000 7000),
       (2013, repartida 19600 12000 7600), (2014, repartida 20600 13000 7600), (2015, repartida 21600 14000 7600),
       (2016, repartida 22600 15000 7600), (2017, repartida 23800 16200 7600)]
  | .religiosos2 =>
      [(2010, repartida 15300 9700 5600), (2011, repartida 17300 10700 6600), (2012, repartida 19300 11700 7700),
       (2013, repartida 21300 12700 8600), (2014, repartida 23300 14700 8600), (2015, repartida 25300 16700 8600),
       (2016, repartida 27300 18700 8600), (2017, repartida 28300 19700 8600)]
  | .voluntario1 =>
      [(2010, simples 17500), (2011, simples 19000), (2012, simples 20500), (2013, simples 22000),
       (2014, simples 23500), (2015, simples 25000), (2016, simples 26900)]
  | .voluntario2 =>
      [(2010, simples 24500), (2011, simples 26000), (2012, simples 27500), (2013, simples 29000),
       (2014, simples 29600)]
  | .voluntario3 false =>
      [(2010, simples 17500), (2011, simples 19000), (2012, simples 20500), (2013, simples 22000),
       (2014, simples 23500), (2015, simples 25000), (2016, simples 26500), (2017, simples 27400)]
  | .voluntario3 true =>
      [(2010, simples 21500), (2011, simples 23000), (2012, simples 24500), (2013, simples 26000),
       (2014, simples 27400)]

/-- Source: Lei 110/2009 [anexo] art. 184 n.ºs 1, 2 and 3 (vigor 2019-09-07). Permanent rate each table leads to; for
the employees, the rows of arts. 79, 112 and 127 in `Law.SegSocial.Rates`. -/
def taxaPermanente : Categoria → Linha
  | .desportistas => repartida r79.global r79.employer r79.worker
  | .ipss | .outrasSemFinsLucrativos => repartida r112.global r112.employer r112.worker
  | .religiosos1 => repartida r127_1.global r127_1.employer r127_1.worker
  | .religiosos2 => repartida r127_2.global r127_2.employer r127_2.worker
  | .voluntario1 => simples 26900
  | .voluntario2 => simples 29600
  | .voluntario3 _ => simples 27400

/-- The line for a reference year, or the permanent rate after the last listed year. -/
def linhaDoAno (c : Categoria) (anoRef : Nat) : Linha :=
  ((tabela c).lookup anoRef).getD (taxaPermanente c)

/-- Source: Lei 110/2009 [anexo] art. 281 n.ºs 1 and 2 (vigor 2011-01-01). Rate on a date. Each line takes effect on
1 January of its year, moved one year forward by art. 6 n.º 2 of the approving law. `none` before the Code. -/
def taxa281 (c : Categoria) (d : Date) : Option Linha :=
  if entradaEmVigor ≤ d then some (linhaDoAno c (anoReferencia d)) else none

/-- All categories. -/
def categorias : List Categoria :=
  [.desportistas, .ipss, .outrasSemFinsLucrativos, .religiosos1, .religiosos2, .voluntario1, .voluntario2,
   .voluntario3 false, .voluntario3 true]

theorem categorias_completa (c : Categoria) : c ∈ categorias := by
  cases c with
  | voluntario3 b => cases b <;> decide
  | _ => decide

/-- The employer's and worker's parts of the line add up to its total (lines without parts pass). -/
def somaCerta (l : Linha) : Bool := l.partes.all fun p => p.1 + p.2 == l.global

/-- **Finding.** One line of art. 281, and only one, has parts that do not add up to its total: alínea e) iii). -/
theorem art281_unica_soma_errada :
    ∀ c ∈ categorias, ∀ p ∈ tabela c, (somaCerta p.2 = false ↔ c = .religiosos2 ∧ p.1 = 2012) := by decide

/-- For alínea e) iii), a worker's part `x` agrees with the stated total and the stated employer's part exactly when it
rises by one point from the line before ("6,6 %"), and then the next step ("8,6 %") is one point too. -/
theorem art281_e_iii_correcao (x : Int) :
    (somaCerta (repartida 19300 11700 x) = true ↔ x = 6600 + 1000) ∧ (x = 6600 + 1000 → 8600 = x + 1000) := by
  have h : somaCerta (repartida 19300 11700 x) = true ↔ (11700 : Int) + x = 19300 := by
    simp only [somaCerta, repartida, Option.all_some, beq_iff_eq]
  rw [h]; omega

/-- In calendar year 2013 the two parts stated for art. 127 n.º 2 charge 0,1 % of the base more than the total rate
stated beside them, for every base. -/
theorem art281_e_iii_excesso (base : Int) (d : Date) (hy : d.y = 2013) (he : entradaEmVigor ≤ d) :
    ∃ g e t, taxa281 .religiosos2 d = some (repartida g e t) ∧
      scaled base e + scaled base t - scaled base g = scaled base 100 := by
  refine ⟨19300, 11700, 7700, ?_, ?_⟩
  · simp only [taxa281, he, if_true, anoReferencia, hy]; rfl
  · simp only [scaled]; omega

/-- Every table ends at the permanent rate, total and parts, so nothing jumps after the last listed year. -/
theorem art281_convergencia : ∀ c ∈ categorias, ((tabela c).getLast?).map (·.2) = some (taxaPermanente c) := by
  decide

/-- No part of a line is larger than in the next one, and the total always rises, by at most two points a year. -/
def passoRegular : List (Nat × Linha) → Bool
  | a :: b :: r =>
      decide (b.1 = a.1 + 1) && decide (a.2.global < b.2.global) && decide (b.2.global ≤ a.2.global + 2000) &&
      (match a.2.partes, b.2.partes with
       | some p, some q => decide (p.1 ≤ q.1) && decide (p.2 ≤ q.2)
       | none, none => true
       | _, _ => false) && passoRegular (b :: r)
  | _ => true

theorem art281_passos : ∀ c ∈ categorias, passoRegular (tabela c) = true := by decide

/-- Volunteer firefighters pay more than the other persons of art. 184 n.º 3 in every reference year from 2010 to 2016;
the two groups pay the same rate from 2017. -/
theorem bombeiros_pagam_mais :
    (∀ a ∈ List.range' 2010 7,
      (linhaDoAno (.voluntario3 false) a).global < (linhaDoAno (.voluntario3 true) a).global) ∧
    linhaDoAno (.voluntario3 false) 2017 = linhaDoAno (.voluntario3 true) 2017 := by decide

/-- Reading the years as written, without art. 6 n.º 2 of the approving law, gives a higher total rate in 2011 for
every category: the line of 2011 instead of the line of 2010. -/
theorem leitura_literal_dos_anos :
    ∀ c ∈ categorias, (linhaDoAno c (anoReferencia entradaEmVigor)).global < (linhaDoAno c entradaEmVigor.y).global := by
  decide

/-! ## Art. 283-A — effects on the record of remunerations -/

/-- How the relevant income is assessed: quarterly (general rule), or yearly for organised accounts (art. 162 n.º 3). -/
inductive Apuramento
  | trimestral | anual
  deriving DecidableEq

/-- A self-employed person with other work. -/
structure Acumulacao where
  apuramento : Apuramento
  /-- Monthly average relevant income, in cents. -/
  rendimentoMensalMedio : Cents
  /-- Also works as an employee under the conditions i) to iii) of art. 157 n.º 1 a). -/
  acumulaNosTermosDoArt157 : Bool

/-- Source: Lei 110/2009 [anexo] art. 163 n.º 4 (vigor 2019-01-01). The person contributes on what exceeds 4 × IAS,
whether the income is assessed quarterly or yearly. -/
def contribuiPeloExcesso (p : Acumulacao) (ias : Cents) : Bool :=
  p.acumulaNosTermosDoArt157 && decide (4 * ias ≤ p.rendimentoMensalMedio)

/-- Source: Lei 110/2009 [anexo] art. 283-A (vigor 2018-01-10). Whether the article lets the remunerations recorded as
self-employed count in the reference remuneration for eventuality `e`: under its conditions, only invalidity, old age
and death. Outside them the article excludes nothing (whether `e` is protected at all is for other articles). -/
def relevaParaReferencia (p : Acumulacao) (ias : Cents) (e : Ev) : Bool :=
  if p.apuramento = .trimestral ∧ 4 * ias ≤ p.rendimentoMensalMedio ∧ p.acumulaNosTermosDoArt157 then
    decide (e ∈ [Ev.invalidez, .velhice, .morte])
  else true

/-- **Finding.** Two persons who contribute on the same excess over 4 × IAS and differ only in the assessment of their
income: the one assessed quarterly has sickness excluded, the one assessed yearly has nothing excluded. -/
theorem art283A_lacuna_apuramento_anual (ias r : Cents) (h : 4 * ias ≤ r) :
    (∀ a, contribuiPeloExcesso ⟨a, r, true⟩ ias = true) ∧
    (∀ e, relevaParaReferencia ⟨.trimestral, r, true⟩ ias e = true ↔ e = .invalidez ∨ e = .velhice ∨ e = .morte) ∧
    (∀ e, relevaParaReferencia ⟨.anual, r, true⟩ ias e = true) := by
  refine ⟨fun _ => by simp [contribuiPeloExcesso, h], fun e => ?_, fun _ => by simp [relevaParaReferencia]⟩
  simp [relevaParaReferencia, h]

end Law.Acts.Lei_110_2009.P004
