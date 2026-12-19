import Law.Common

/-!
# Varios — batch 1874

Articles formalized:
* DL 100/2003 [decreto] arts. 4, 13 (90-day stability check of sports equipment already in service;
  classification of labelling / manual violations as "contraordenação económica grave").
* DL 25/2005 [decreto] arts. 3, 7, 8, 12, 18, 23 (salted cod: salt/humidity classes, commercial
  categories and weight types, defects and sales ban, minimum samples, accessory sanctions, entry into force).
* DL 174/2007 [decreto] art. 20 (12-month transitional period for vinegar labelled under DL 58/85).
* DL 90/2008 [decreto] arts. 3, 6 (two-month regulation deadline for the 2008 application; application
  from the 2008-2009 academic year).
* DL 84/2012 [corpo] arts. 12, 13-A, 14 (IGFSS accounts deadline, instalment sales of real estate,
  intermediate management pay percentages).
* DL 122/2014 [decreto] arts. 16, 31, 34, 36 (10-working-day reply deadline, coima frames, split of the
  coimas, entry into force).
* DL 12/2018 [corpo] arts. 8, 9, 11, 18, 19 (AGIF: board composition and advisers' pay, regional
  coordinators cap, advisory council and its 2/3 convocation, installation committee, sub-regional
  coordination units).

Triaged: DL 122/2014 art. 33 (`organisational`).

## Modelling choices and readings
* Percentages of salt/humidity in tenths of a percent (`Nat`); fish weights and net weights in grams.
* Periods "N dias após a publicação" = publication date + N calendar days (`Date.addDays`); publication
  dates are the ones in the DB header of each act. "Dia seguinte ao da sua publicação" = publication + 1
  (DL 174/2007 art. 22; DL 90/2008 art. 7; read from the DB). Month periods use `addMonths`
  (same day k months later, clamped to the last day of the month).
* DL 100/2003 art. 4: the publication date of the despacho conjunto is a parameter (not in the DB).
* DL 100/2003 art. 13: the RJCE frames for "grave" economic offences are not in the DB text of DL 9/2021
  (only its decreto part is stored), so only the classification is encoded.
* DL 25/2005 art. 3: the preparation steps (sangrado, eviscerado, … , lavado) are `Bool` inputs; the
  yellow colour of alínea d) is a `Bool` input.
* DL 25/2005 art. 7 n.º 1: 1.ª categoria is read literally ("sem quaisquer defeitos, na acepção do
  artigo 8.º"); 2.ª categoria = "partido, amputado ou apenas com os defeitos" a) to f). The weight types of
  n.º 2 take the category as an input.
* DL 25/2005 art. 18 n.º 2: "duração máxima de dois anos" = 24 months from the trânsito em julgado;
  alínea a) (perda de objectos) has no duration.
* DL 84/2012 art. 14: pay as `scaled base rate` (milli-percent, exact).
* DL 12/2018 art. 8 n.º 6: the subject of "auferem" is read as the adjuntos; "40 % daquele valor" has two
  readings (40 % of the adjunto's base, or of the president's base), both encoded.
* DL 12/2018 art. 11 n.º 4: "dois terços dos seus membros" counts the nine members of n.º 2 (invited
  entities of n.º 5 are not members).

## Theorems
* `dl100_mencao_n4_fora_art13` (DL 100/2003 art. 13 vs art. 6 n.º 4).
* `classes_sal_disjuntas`, `classes_sal_cobrem` (DL 25/2005 art. 3).
* `partido_sem_defeitos_ambas_categorias`, `categorizado_vendavel` (DL 25/2005 arts. 7/8).
* `tipo_bacalhau_1a_monotono` (DL 25/2005 art. 7 n.º 2 a)).
* `amostras_mais_pesadas_menos` (DL 25/2005 art. 12).
* `dl25_vigor_data`, `dl122_vigor_data`, `vinagre_ultimo_dia`, `dl90_prazo_data` (date computations).
* `gabinete_1grau_igual_unidade_2grau` (DL 84/2012 art. 14).
* `coima_singular_coletiva_disjuntas`, `reparticao_soma_total` (DL 122/2014 arts. 31/34).
* `adjuntos_leituras_diferem` (DL 12/2018 art. 8 n.º 6), `convocacao_seis_de_nove` (art. 11 n.º 4).

## Findings
None.

## Notes (not findings)
* DL 100/2003 art. 13 n.º 1 does not list art. 6 n.º 4 (affixing the conformity mention to equipment
  that does not meet the conditions); art. 12 sends everything else to DL 141/2009 arts. 22–23, so this
  is not a gap in sanctions.
* DL 25/2005 art. 7 n.º 1: a broken ("partido") fish without any art. 8 defect satisfies the literal
  wording of both a) and b) (`partido_sem_defeitos_ambas_categorias`); the natural reading puts it in
  the 2.ª categoria. Fish with any defect h) to p) is in neither category, which matches the sales ban
  of art. 8 n.º 2 (`categorizado_vendavel`).
* DL 25/2005 art. 3: salt ≥ 16 % with humidity > 58 %, or salt 12–16 % with humidity > 45 %, fits no
  class; art. 12 gives no sample count for units under 100 g. Art. 8 g) is revoked (still listed in
  n.º 2 "g) a p)"; harmless).
* DL 84/2012 art. 14: the diretor de gabinete (1.º grau, n.º 1) is paid the same 70 % as the diretor de
  unidade (2.º grau); art. 13-A n.º 2 admits instalments only for Administração Central or Local buyers.
* DL 122/2014 art. 34 a): "para a entidade certificadora, ou para a ANSR" does not say when each applies.
* Spent rules formalized anyway: DL 174/2007 art. 20, DL 90/2008 arts. 3/6, DL 12/2018 arts. 18/19.
* Left out: DL 12/2018 art. 8 n.ºs 2–5, art. 11 n.ºs 1–3 a)–c) competences, art. 18 n.º 4/6, art. 19
  n.ºs 2–4, 6 (organisational); DL 100/2003 art. 13 n.ºs 2–4 (competence, RJCE split).
-/

namespace Law.Acts.Varios.P1874
open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 100/2003 arts. 4 and 13 -/

/-- Source: DL 100/2003 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Last day for the stability and solidity check of equipment already in service: 90 days from the publication of the despacho conjunto of n.º 2. -/
def dl100PrazoVerificacao (publicacaoDespacho : Date) : Date := Date.addDays publicacaoDespacho 90

/-- Source: DL 100/2003 [decreto] art. 4 n.ºs 1-2 (vigor 1900-01-01). The check of equipment already in service complies when done by a recognised body, by the entity responsible, within the 90 days. -/
def dl100VerificacaoCumprida (jaEmServico organismoReconhecido : Bool)
    (publicacaoDespacho dataVerificacao : Date) : Bool :=
  !jaEmServico || (organismoReconhecido && dataVerificacao ≤ dl100PrazoVerificacao publicacaoDespacho)

/-- Provisions of DL 100/2003 that equipment may violate when placed on the market. -/
inductive Dl100Violacao | art6n1 | art6n2 | art6n3 | art6n4 | art6n5 | art7
  deriving DecidableEq, Repr

inductive ClasseCOE | grave
  deriving DecidableEq, Repr

/-- Source: DL 100/2003 [decreto] art. 13 n.º 1 (vigor 2004-04-15). Placing on the market in breach of art. 6 n.ºs 1, 2, 3, 5 or art. 7 is a "contraordenação económica grave" (RJCE); other provisions are not classified here. -/
def dl100Classe : Dl100Violacao → Option ClasseCOE
  | .art6n4 => none
  | _ => some .grave

/-- Source: DL 100/2003 [decreto] art. 13 n.ºs 2-3 (vigor 2004-04-15). ASAE supervises and instructs; the inspetor-geral of ASAE applies the coimas. -/
inductive Dl100Competencia | asaeInstrucao | inspetorGeralAsae
  deriving DecidableEq, Repr

/-- Art. 6 n.º 4 (conditions for the conformity mention) is the only art. 6/7 rule outside art. 13. -/
theorem dl100_mencao_n4_fora_art13 (v : Dl100Violacao) :
    dl100Classe v = none ↔ v = .art6n4 := by
  cases v <;> decide

/-! ## DL 25/2005 art. 3 — salt and humidity classes -/

/-- Analytical and process facts of a salted fish product (percentages in tenths of a percent). -/
structure Produto where
  sal : Nat
  humidade : Nat
  /-- sangrado, eviscerado, descabeçado, escalado ou filetado -/
  preparadoVerde : Bool
  /-- sangrado, eviscerado, descabeçado, escalado e lavado (and dried for b)–d)) -/
  preparadoLavadoSeco : Bool
  coloracaoAmarelada : Bool
  deriving Repr

inductive ClasseSal | verde | semiSeco | seco | curaAmarela
  deriving DecidableEq, Repr

/-- Source: DL 25/2005 [decreto] art. 3 a)-d) (vigor 1900-01-01). Salt ≥ 16 % and humidity in (51, 58] (verde), (47, 51] (semi-seco), ≤ 47 (seco); cura amarela: salt in [12, 16), humidity ≤ 45 %, yellow colour. -/
def classeSal (p : Produto) : ClasseSal → Bool
  | .verde => p.preparadoVerde && 160 ≤ p.sal && 510 < p.humidade && p.humidade ≤ 580
  | .semiSeco => p.preparadoLavadoSeco && 160 ≤ p.sal && 470 < p.humidade && p.humidade ≤ 510
  | .seco => p.preparadoLavadoSeco && 160 ≤ p.sal && p.humidade ≤ 470
  | .curaAmarela => p.preparadoLavadoSeco && 120 ≤ p.sal && p.sal < 160 && p.humidade ≤ 450 &&
      p.coloracaoAmarelada

/-- The four classes never overlap. -/
theorem classes_sal_disjuntas (p : Produto) (c₁ c₂ : ClasseSal)
    (h₁ : classeSal p c₁ = true) (h₂ : classeSal p c₂ = true) : c₁ = c₂ := by
  cases c₁ <;> cases c₂ <;> simp_all [classeSal] <;> omega

/-- Washed and dried product with salt ≥ 16 % and humidity ≤ 51 % is always semi-seco or seco. -/
theorem classes_sal_cobrem (p : Produto) (hp : p.preparadoLavadoSeco = true)
    (hs : 160 ≤ p.sal) (hh : p.humidade ≤ 510) :
    classeSal p .semiSeco = true ∨ classeSal p .seco = true := by
  simp only [classeSal, hp, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-! ## DL 25/2005 arts. 7 and 8 — defects, categories, types -/

/-- Source: DL 25/2005 [decreto] art. 8 n.º 1 (vigor 2006-01-04). Defects a) to p) (g) revoked). -/
inductive Defeito | a | b | c | d | e | f | h | i | j | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: DL 25/2005 [decreto] art. 8 n.º 1 c)-d) (vigor 2006-01-04). Measured thresholds: shallow cracks on more than 15 % of the fish in a continuous zone or more than one third of the surface; blood/liver spots on more than 5 % of the surface (areas in tenths of a percent). -/
def defeitoMedido (fendasZonaContinua fendasTotal manchasSangue : Nat) : List Defeito :=
  (if 150 < fendasZonaContinua || 3 * fendasTotal > 1000 then [.c] else []) ++
  (if 50 < manchasSangue then [.d] else [])

/-- Source: DL 25/2005 [decreto] art. 8 n.º 2 (vigor 2006-01-04). Defects g) to p) bar display for sale and sale to the final consumer. -/
def defeitoImpedeVenda : Defeito → Bool
  | .a | .b | .c | .d | .e | .f => false
  | _ => true

/-- Source: DL 25/2005 [decreto] art. 8 n.º 2 (vigor 2006-01-04). Whether the product may be displayed or sold to the final consumer. -/
def vendavel (ds : List Defeito) : Bool := ds.all (fun x => !defeitoImpedeVenda x)

/-- Physical state of a fish for art. 7 n.º 1. -/
structure Peixe where
  defeitos : List Defeito
  partido : Bool
  amputado : Bool
  deriving Repr

inductive Categoria | primeira | segunda
  deriving DecidableEq, Repr

/-- Source: DL 25/2005 [decreto] art. 7 n.º 1 (vigor 1900-01-01). 1.ª categoria: no art. 8 defect; 2.ª categoria: broken, amputated or only with defects a) to f). -/
def emCategoria (x : Peixe) : Categoria → Bool
  | .primeira => x.defeitos.isEmpty
  | .segunda => (x.partido || x.amputado || !x.defeitos.isEmpty) &&
      x.defeitos.all (fun x => !defeitoImpedeVenda x)

/-- Literal overlap: a broken fish with no art. 8 defect meets both a) and b). -/
theorem partido_sem_defeitos_ambas_categorias :
    emCategoria ⟨[], true, false⟩ .primeira = true ∧ emCategoria ⟨[], true, false⟩ .segunda = true := by
  decide

/-- A fish in either category may be sold to the final consumer (art. 7 n.º 1 vs art. 8 n.º 2). -/
theorem categorizado_vendavel (x : Peixe) (c : Categoria) (h : emCategoria x c = true) :
    vendavel x.defeitos = true := by
  cases c
  · simp only [emCategoria, List.isEmpty_iff] at h
    simp [vendavel, h]
  · simp only [emCategoria, Bool.and_eq_true] at h
    exact h.2

/-- Commercial types of art. 7 n.º 2. -/
inductive TipoComercial
  | especial | graudo | crescido | corrente | miudo
  | sortidoMais3 | sortido2a3 | sortido1a2 | sortido05a1 | sortidoAte05
  | grande | medio | pequeno | sortidoAfins
  deriving DecidableEq, Repr

/-- Source: DL 25/2005 [decreto] art. 7 n.º 2 a) (vigor 1900-01-01). Type of dried salted cod by category and weight (grams). -/
def tipoBacalhau (c : Categoria) (g : Nat) : TipoComercial :=
  match c with
  | .primeira =>
    if 3000 < g then .especial else if 2000 < g then .graudo else if 1000 < g then .crescido
    else if 500 < g then .corrente else .miudo
  | .segunda =>
    if 3000 < g then .sortidoMais3 else if 2000 < g then .sortido2a3 else if 1000 < g then .sortido1a2
    else if 500 < g then .sortido05a1 else .sortidoAte05

/-- Source: DL 25/2005 [decreto] art. 7 n.º 2 b) (vigor 1900-01-01). Type of dried salted related species: 1.ª categoria by weight; ≤ 0,5 kg and all 2.ª categoria are "Sortido". -/
def tipoAfins (c : Categoria) (g : Nat) : TipoComercial :=
  match c with
  | .primeira =>
    if 2000 < g then .grande else if 1000 < g then .medio else if 500 < g then .pequeno else .sortidoAfins
  | .segunda => .sortidoAfins

/-- Source: DL 25/2005 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The types apply to non-prepacked products and to prepacked ones containing a single fish or half fish (even cut in slices). -/
def tipoAplicavel (preEmbalado : Bool) (pecas2 : Nat) : Bool :=
  -- `pecas2`: number of half-fish in the package (1 = half fish, 2 = one fish)
  !preEmbalado || (1 ≤ pecas2 && pecas2 ≤ 2)

def rankBacalhau1 : TipoComercial → Nat
  | .miudo => 0 | .corrente => 1 | .crescido => 2 | .graudo => 3 | .especial => 4 | _ => 0

/-- Heavier 1.ª categoria cod never gets a lower type. -/
theorem tipo_bacalhau_1a_monotono (g₁ g₂ : Nat) (h : g₁ ≤ g₂) :
    rankBacalhau1 (tipoBacalhau .primeira g₁) ≤ rankBacalhau1 (tipoBacalhau .primeira g₂) := by
  simp only [tipoBacalhau]
  repeat' split
  all_goals simp only [rankBacalhau1]
  all_goals omega

/-! ## DL 25/2005 art. 12 — samples -/

/-- Source: DL 25/2005 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Minimum samples per lot: 10 units of net weight in [100 g, 1000 g), 5 units of ≥ 1000 g; none set below 100 g. -/
def amostrasMinimas (pesoLiquido : Nat) : Option Nat :=
  if 1000 ≤ pesoLiquido then some 5 else if 100 ≤ pesoLiquido then some 10 else none

/-- Source: DL 25/2005 [decreto] art. 12 n.ºs 2-3 (vigor 1900-01-01). Samples taken in duplicate: one is analysed, the duplicate is kept for complaints. -/
def unidadesColhidas (pesoLiquido : Nat) : Option Nat := (amostrasMinimas pesoLiquido).map (2 * ·)

theorem amostras_mais_pesadas_menos (w₁ w₂ n₁ n₂ : Nat) (h : w₁ ≤ w₂)
    (h₁ : amostrasMinimas w₁ = some n₁) (h₂ : amostrasMinimas w₂ = some n₂) : n₂ ≤ n₁ := by
  simp only [amostrasMinimas] at h₁ h₂
  repeat' split at h₁
  all_goals repeat' split at h₂
  all_goals simp only [Option.some.injEq, reduceCtorEq] at h₁ h₂
  all_goals omega

/-! ## DL 25/2005 arts. 18 and 23 -/

/-- Source: DL 25/2005 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Accessory sanctions a) to g). -/
inductive SancaoAcessoria | perdaObjectos | interdicao | privacaoSubsidio | feiras | concursos
  | encerramento | suspensao
  deriving DecidableEq, Repr

/-- Source: DL 25/2005 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Maximum duration in months of sanctions b) onwards (two years); a) has none. -/
def duracaoMaximaMeses : SancaoAcessoria → Option Nat
  | .perdaObjectos => none
  | _ => some 24

/-- Source: DL 25/2005 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Latest end of a sanction b)–g), counted from the trânsito em julgado of the final conviction. -/
def fimSancao (s : SancaoAcessoria) (transito : Date) : Option Date :=
  (duracaoMaximaMeses s).map (addMonths transito)

/-- Source: DL 25/2005 [decreto] art. 23 (vigor 1900-01-01). Entry into force 90 days after publication (DR n.º 20/2005 of 2005-01-28). -/
def dl25Vigor : Date := Date.addDays ⟨2005, 1, 28⟩ 90

theorem dl25_vigor_data : dl25Vigor = ⟨2005, 4, 28⟩ := by decide +kernel

/-! ## DL 174/2007 art. 20 -/

/-- Source: DL 174/2007 [decreto] art. 22 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 88/2007 of 2007-05-08). -/
def dl174Vigor : Date := Date.addDays ⟨2007, 5, 8⟩ 1

/-- Source: DL 174/2007 [decreto] art. 20 (vigor 1900-01-01). Vinegar labelled under DL 58/85 may be marketed during the 12 months from entry into force, provided the product meets this decree-law's characteristics. -/
def vinagreRotulagemAntigaAdmitida (d : Date) (produtoConforme : Bool) : Bool :=
  produtoConforme && dl174Vigor ≤ d && d < addMonths dl174Vigor 12

theorem vinagre_ultimo_dia :
    vinagreRotulagemAntigaAdmitida ⟨2008, 5, 8⟩ true = true ∧
    vinagreRotulagemAntigaAdmitida ⟨2008, 5, 9⟩ true = false := by decide +kernel

/-! ## DL 90/2008 arts. 3 and 6 -/

/-- Source: DL 90/2008 [decreto] art. 7 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 104/2008 of 2008-05-30). -/
def dl90Vigor : Date := Date.addDays ⟨2008, 5, 30⟩ 1

/-- Source: DL 90/2008 [decreto] art. 3 (vigor 1900-01-01). For the 2008 application, the regulation of the amended art. 20-A of DL 296-A/98 is approved within two months of entry into force. -/
def dl90PrazoRegulamentacao : Date := addMonths dl90Vigor 2

theorem dl90_prazo_data : dl90PrazoRegulamentacao = ⟨2008, 7, 31⟩ := by decide +kernel

/-- Source: DL 90/2008 [decreto] art. 6 (vigor 1900-01-01). The amendments apply from access to higher education in academic year 2008-2009 inclusive (`anoInicio` = first calendar year of the academic year). -/
def dl90Aplicavel (anoInicio : Nat) : Bool := 2008 ≤ anoInicio

/-! ## DL 84/2012 arts. 12, 13-A, 14 -/

/-- Source: DL 84/2012 [corpo] art. 12 (vigor 2026-03-01). Annual report and accounts of year `ano` are submitted for approval, with the fiscal único's opinion, by 31 March of the following year. -/
def igfssContasTempestivas (ano : Nat) (submissao : Date) (comParecerFiscalUnico : Bool) : Bool :=
  comParecerFiscalUnico && submissao ≤ ⟨ano + 1, 3, 31⟩

/-- Buyer of an IGFSS property. -/
inductive Adquirente | adminCentral | adminLocal | outro
  deriving DecidableEq, Repr

/-- Source: DL 84/2012 [corpo] art. 13-A n.ºs 2-3 (vigor 1900-01-01). Payment in instalments only for Central or Local Administration buyers, up to 120 months, with a payment guarantee on the property (late-payment interest rate as for debts to the State: parameter). -/
def prestacionalAdmitido (a : Adquirente) (meses : Nat) (garantiaSobreImovel : Bool) : Bool :=
  (a == .adminCentral || a == .adminLocal) && meses ≤ 120 && garantiaSobreImovel

/-- Source: DL 84/2012 [corpo] art. 13-A n.º 1 (vigor 1900-01-01). The general State real-estate regime (DL 280/2007) does not apply to IGFSS social-security real estate. -/
def regimeGeralEstadoAplica (patrimonioImobiliarioSS : Bool) : Bool := !patrimonioImobiliarioSS

inductive CargoIntermedio | diretorDepartamento | diretorGabinete | diretorUnidade | coordenadorNucleo
  deriving DecidableEq, Repr

/-- Source: DL 84/2012 [corpo] art. 14 n.ºs 1-2 (vigor 2026-03-01). Grade: directors of department and of office are 1.º grau; directors of unit and coordinators of núcleo are 2.º grau. -/
def grau : CargoIntermedio → Nat
  | .diretorDepartamento | .diretorGabinete => 1
  | .diretorUnidade | .coordenadorNucleo => 2

/-- Source: DL 84/2012 [corpo] art. 14 n.º 3 (vigor 2026-03-01). Base pay as a percentage of the board member's (milli-percent): 80 %, 70 %, 70 %, 55 %. -/
def percentagem : CargoIntermedio → Rate
  | .diretorDepartamento => 80000
  | .diretorGabinete | .diretorUnidade => 70000
  | .coordenadorNucleo => 55000

/-- Source: DL 84/2012 [corpo] art. 14 n.ºs 3-4 (vigor 2026-03-01). Base pay and representation expenses (exact, in 10⁻⁵ cent) from the board member's amounts. -/
def remuneracao (c : CargoIntermedio) (baseVogal : Cents) : Int := scaled baseVogal (percentagem c)
def despesasRepresentacao (c : CargoIntermedio) (despVogal : Cents) : Int := scaled despVogal (percentagem c)

theorem gabinete_1grau_igual_unidade_2grau :
    grau .diretorGabinete < grau .diretorUnidade ∧
    percentagem .diretorGabinete = percentagem .diretorUnidade := by decide

/-! ## DL 122/2014 arts. 16, 31, 34, 36 -/

/-- Source: DL 122/2014 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The owner answers in writing the coordinating auditor's requests within 10 working days. -/
def esclarecimentosTempestivos (diasUteisDecorridos : Nat) (escrito : Bool) : Bool :=
  escrito && diasUteisDecorridos ≤ 10

inductive Pessoa | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 122/2014 [decreto] art. 31 (vigor 1900-01-01). Offences a)–d) and who commits them. -/
inductive InfracaoASR | semASR | naoVerificouAuditorCoord | naoVerificouEquipa | impedimento
  deriving DecidableEq, Repr

inductive Agente | donoObra | auditorCoordenador | auditor
  deriving DecidableEq, Repr

/-- Source: DL 122/2014 [decreto] art. 31 a)-d) (vigor 1900-01-01). The agent of each offence: owner (a, b), coordinating auditor (c), auditor (d). -/
def agente : InfracaoASR → Agente
  | .semASR | .naoVerificouAuditorCoord => .donoObra
  | .naoVerificouEquipa => .auditorCoordenador
  | .impedimento => .auditor

/-- Source: DL 122/2014 [decreto] art. 31 (vigor 1900-01-01). Coima frame (cents): 200 € to 3 740 € for natural persons, 5 000 € to 30 000 € for legal persons. -/
def molduraASR : Pessoa → Cents × Cents
  | .singular => (20000, 374000)
  | .coletiva => (500000, 3000000)

/-- Source: DL 122/2014 [decreto] art. 31 (vigor 1900-01-01). A coima is within the legal frame. -/
def coimaASRValida (p : Pessoa) (x : Cents) : Bool := (molduraASR p).1 ≤ x && x ≤ (molduraASR p).2

theorem coima_singular_coletiva_disjuntas (x : Cents) :
    ¬ (coimaASRValida .singular x = true ∧ coimaASRValida .coletiva x = true) := by
  simp only [coimaASRValida, molduraASR, Bool.and_eq_true, decide_eq_true_eq]
  unfold Cents at *; omega

/-- Source: DL 122/2014 [decreto] art. 34 (vigor 2023-01-08). Split of the coimas (exact, 10⁻⁵ cent): 40 % to the certifying entity or ANSR, 60 % to the State. -/
def parteEntidade (x : Cents) : Int := scaled x 40000
def parteEstado (x : Cents) : Int := scaled x 60000

theorem reparticao_soma_total (x : Cents) : parteEntidade x + parteEstado x = scaled x 100000 := by
  show x * 40000 + x * 60000 = x * 100000
  rw [← Int.mul_add]; rfl

/-- Source: DL 122/2014 [decreto] art. 36 (vigor 1900-01-01). Entry into force 60 days after publication (DR n.º 153/2014 of 2014-08-11). -/
def dl122Vigor : Date := Date.addDays ⟨2014, 8, 11⟩ 60

theorem dl122_vigor_data : dl122Vigor = ⟨2014, 10, 10⟩ := by decide +kernel

/-! ## DL 12/2018 arts. 8, 9, 11, 18, 19 -/

/-- Source: DL 12/2018 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The board is a president and two members (3), recruited by competition. -/
def conselhoDiretivoValido (presidentes vogais : Nat) (porConcurso : Bool) : Bool :=
  presidentes == 1 && vogais == 2 && porConcurso

/-- Source: DL 12/2018 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Five advisers; each earns 60 % of the president's base pay. -/
def numeroAdjuntos : Nat := 5
def adjuntoBase (basePresidente : Cents) : Int := scaled basePresidente 60000

/-- Source: DL 12/2018 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Representation expenses "40 % daquele valor": reading A = 40 % of the adviser's base; reading B = 40 % of the president's base (10⁻¹⁰ cent units for both). -/
def adjuntoRepresentacaoA (basePresidente : Cents) : Int := adjuntoBase basePresidente * 40000
def adjuntoRepresentacaoB (basePresidente : Cents) : Int := scaled basePresidente 40000 * 100000

theorem adjuntos_leituras_diferem (b : Cents) (hb : 0 < b) :
    adjuntoRepresentacaoA b < adjuntoRepresentacaoB b := by
  simp only [adjuntoRepresentacaoA, adjuntoRepresentacaoB, adjuntoBase, scaled]
  unfold Cents at *; omega

/-- Source: DL 12/2018 [corpo] art. 9 n.ºs 1, 3 (vigor 1900-01-01). The president may designate up to five regional coordinators, in comissão de serviço. -/
def coordenadoresRegionaisValido (n : Nat) (comissaoServico : Bool) : Bool := n ≤ 5 && comissaoServico

/-- Source: DL 12/2018 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Advisory council: the AGIF president plus eight representatives (a)–i)). -/
def membrosConselhoConsultivo : Nat := 9

/-- Source: DL 12/2018 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Two ordinary meetings a year; an extraordinary one when the president deems it necessary or at the request of two thirds of the members. -/
def reunioesOrdinariasCumpridas (n : Nat) : Bool := n == 2
def extraordinariaConvocada (presidenteEntende : Bool) (requerentes : Nat) : Bool :=
  presidenteEntende || 3 * requerentes ≥ 2 * membrosConselhoConsultivo

theorem convocacao_seis_de_nove (r : Nat) : extraordinariaConvocada false r = true ↔ 6 ≤ r := by
  simp only [extraordinariaConvocada, membrosConselhoConsultivo, Bool.false_or, decide_eq_true_eq]
  omega

/-- Source: DL 12/2018 [corpo] art. 18 n.ºs 2-3 (vigor 1900-01-01). The installation committee (two Estrutura de Missão representatives plus the Secretary-General, unpaid) completes installation procedures by 2018-12-31. -/
def comissaoInstaladoraMembros : Nat := 2 + 1
def instalacaoTempestiva (d : Date) : Bool := d ≤ ⟨2018, 12, 31⟩

/-- Source: DL 12/2018 [corpo] art. 18 n.º 5 (vigor 1900-01-01). The Secretary-General of the PCM authorises AGIF expenditure until the board is installed. -/
def sgAutorizaDespesa (conselhoInstalado : Bool) : Bool := !conselhoInstalado

/-- Source: DL 12/2018 [corpo] art. 19 n.ºs 1, 5, 7 (vigor 1900-01-01). Sub-regional units may be set up during 2018; at most 25 heads (and no more than the statutes fix); transfer to ICNF by 2021. -/
def nucleoSubRegionalConstituivel (ano : Nat) : Bool := ano == 2018
def chefesNucleoValido (n dotacaoEstatutos : Nat) : Bool := n ≤ dotacaoEstatutos && n ≤ 25
def transicaoIcnfTempestiva (ano : Nat) : Bool := ano ≤ 2021

/-- Source: DL 12/2018 [corpo] art. 19 n.º 6 (vigor 1900-01-01). Heads of sub-regional unit are paid as intermediate managers of 1.º grau. -/
def chefeNucleoGrauEquiparado : Nat := 1

end Law.Acts.Varios.P1874
