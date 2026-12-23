import Law.Common

/-!
# Decreto-Lei n.º 197/99 (decreto), batch 001: arts. 17-25 and 29

## Validity
DL 18/2008 [decreto] art. 14 n.º 1 f) revoked DL 197/1999 «com excepção dos artigos 16.º a 22.º e
29.º», six months after its publication of 2008-01-29 (art. 18 n.º 1): the DB gives 2008-07-30.
* Arts. 23, 24 and 25 are revoked: this module formalizes their text before the revocation. The old
  regime was kept for the procedures started up to and including that day: the new Code applies
  only to those «iniciados após a data da sua entrada em vigor» (art. 16 n.º 1).
* Arts. 17 to 22 and 29 are in force. The DB gives them as restored by Resolução da Assembleia da
  República n.º 86/2011 from 2011-04-16; arts. 19 and 22 have later amendments.

## Formalized
* art. 17: competence to authorize expenditure on lease/purchase of goods and services (general limits, limits for
  expenditure in ministerially approved activity plans, limits for legally approved multi-year plans).
* art. 18: the same for local authorities (n.º 1) and direct-administration works (n.º 2, limit raisable by the
  deliberative assembly).
* art. 19: insurance expenditure (prior authorization, exceptions, sector-minister authorization up to 50 000 EUR / 1 year).
* art. 20: lease of real estate (minister, or minister plus Minister of Finance above 40 000 contos a year; abroad;
  foreign-language contracts need an official translation).
* art. 21: increases of an authorized amount (10 % rule and who then decides).
* art. 22: multi-year expenditure (joint portaria, exemptions, end-of-year commitments, additional expenditure).
* arts. 23 and 24: estimation of the global value of contracts for goods / services.
* art. 25: lots (sum rule; services lots exempt from chapter XIII).
* art. 29: delegation of the local-authority competences.

## Modelling choices and readings
* Old amounts are in **contos** (1 conto = 1 000 escudos) as plain `Nat`; the statute gives no euro conversion for them and
  none is invented here. Amounts stated in euros are `Cents`.
* A limit is `Limite`: `ate n` ("até n contos", inclusive), `semLimite`, or `semCompetencia` (the entity is not named in
  that paragraph).
* Art. 17 n.os 2 and 3 say the expenditure "podem ser autorizadas": read as an *additional* competence on top of n.º 1
  (never a restriction). The two plan regimes are `Bool` facts of the expenditure.
* Art. 21 n.º 1 "o respectivo custo total": read as the cumulative cost of all changes, variants, price revisions and
  additional contracts, compared with 10 % of the limit of the initial competence (`limiteInicial`, supplied by the
  caller because it depends on which paragraph of art. 17 was used). Test is `10 * acrescimo <= limite` (exact).
  When the limit is `semLimite` the competence always stays. If the 10 % is exceeded, the competent entity is any
  entity that art. 17 makes competent for the initial plus the increase.
* Art. 19 n.º 3 "não exceda ... o prazo de vigência de um ano": read as at most 12 months; the sector minister alone
  suffices (otherwise n.º 3 would add nothing to n.º 1). Mandatory-insurance exceptions of n.º 2 prevail over n.º 3.
* Art. 20 n.º 1: "sem prejuízo do regime especial do DL 228/95" is the `Bool` `regimeEspecial228`; the article then
  states no rule. The renda anual is in contos; 40 000 contos exactly is n.º 1 a).
* Art. 22: "ano económico" is not defined; the 60 days are `diasAteFimAnoEconomico`. "o prazo de execução de três
  anos" is read as at most 36 months and "limite de 500 000,00 euros em cada um dos anos" as the largest annual charge.
  "dois duodécimos" is `12 * encargos <= 2 * verba`. n.º 5 requires that the initial contract had the portaria and the
  new charges have cabimento; the authority is then fixed by art. 21 and no new portaria is needed.
  n.º 7 (despacho conjunto) is a `Bool` fact.
* Arts. 23 and 24: the statute gives alternative bases joined by "ou"; each alternative is a separate function and the
  caller chooses. Unit prices are inputs because the text only speaks of the number of units. The "48.º" in the DB text
  of art. 23 n.º 3 b) and art. 24 n.º 2 b) is a footnote-marker artefact and is read as 48 months.
* Art. 25 n.º 2: read lot by lot, a lot is dispensed when its own estimated value is below 80 000 EUR and all lots below
  that limit together do not exceed 20 % of the value of all lots.
* Art. 29: delegation ceilings are in contos; n.º 1 is the `Bool` "no âmbito das respectivas atribuições".

## What the theorems show
* Art. 17: the five entities of n.º 1 are ordered by competence, whatever the plan regimes (`art17_hierarquia_*`);
  the plan regimes only add competence (`art17_regimes_acrescem`).
* Art. 21: the 10 % rule lets an entity authorize up to 110 % of its limit (`art21_ate_110_por_cento`).
* Art. 19 / 20 / 22: precise boundaries and which exemption wins.
* Art. 24: a fixed contract longer than 48 months is estimated at 48 months only (`art24_n2_limitado_a_48_meses`).
* Art. 29: the delegation ceilings exceed the delegating president's own competence under art. 18
  (`art29_delegacao_presidente_camara_acima_da_competencia_propria`).

## Findings
None: the apparent oddities (110 % ceiling, delegation above own competence) are consequences of the text, not
inconsistencies.

## Left out
* The content of the "regime especial" of DL 228/95 and chapter XIII; which entities art. 2 d) and e) are (a `Bool`).
* Art. 22 n.º 4 (the declaration replaces the cabimento information) is only reflected by not requiring a separate
  cabimento in n.º 3; art. 20 n.º 3's translation duty is encoded as a compliance predicate.
-/

namespace Law.Acts.DL_197_1999.P001

open Law

/-- A limit on the amount an entity can authorize (contos). -/
inductive Limite where
  | ate (contos : Nat)
  | semLimite
  | semCompetencia
  deriving DecidableEq, Repr

/-- Whether an amount in contos is covered by the limit. -/
def Limite.cobre : Limite → Nat → Bool
  | .ate n, v => decide (v ≤ n)
  | .semLimite, _ => true
  | .semCompetencia, _ => false

/-! ## Article 17 -/

/-- The entities of art. 17. `dirGeral` stands for "directores-gerais ou equiparados e órgãos máximos dos serviços com
autonomia administrativa"; `orgaoMaxAAF` for "órgãos máximos dos organismos dotados de autonomia administrativa e
financeira". -/
inductive Entidade17 where
  | dirGeral
  | orgaoMaxAAF
  | ministro
  | primeiroMinistro
  | conselhoMinistros
  deriving DecidableEq, Repr

/-- Source: DL 197/1999 [decreto] art. 17 n.º 1 (vigor 2011-04-16). Limits of n.º 1 a) to e) in contos. -/
def limite17n1 : Entidade17 → Limite
  | .dirGeral => .ate 20000
  | .orgaoMaxAAF => .ate 40000
  | .ministro => .ate 750000
  | .primeiroMinistro => .ate 1500000
  | .conselhoMinistros => .semLimite

/-- Source: DL 197/1999 [decreto] art. 17 n.º 2 (vigor 2011-04-16). Limits of n.º 2 (expenditure itemized in a
ministerially approved activity plan); other entities are not named. -/
def limite17n2 : Entidade17 → Limite
  | .dirGeral => .ate 30000
  | .orgaoMaxAAF => .ate 60000
  | _ => .semCompetencia

/-- Source: DL 197/1999 [decreto] art. 17 n.º 3 (vigor 2011-04-16). Limits of n.º 3 (legally approved multi-year plans
or programmes); ministers and the Prime Minister have no limit. -/
def limite17n3 : Entidade17 → Limite
  | .dirGeral => .ate 100000
  | .orgaoMaxAAF => .ate 200000
  | .ministro => .semLimite
  | .primeiroMinistro => .semLimite
  | .conselhoMinistros => .semCompetencia

/-- An expenditure on lease or purchase of goods or services. -/
structure Despesa17 where
  /-- Amount in contos. -/
  valor : Nat
  /-- Itemized in an activity plan that was approved by the minister (n.º 2). -/
  planoActividadeAprovado : Bool
  /-- Execution of a legally approved multi-year plan or programme (n.º 3). -/
  planoPlurianualLegal : Bool

/-- Source: DL 197/1999 [decreto] art. 17 n.os 1 a 3 (vigor 2011-04-16). Whether entity `e` is competent to authorize the
expenditure: under n.º 1, or under n.º 2 / n.º 3 when the expenditure belongs to such a plan. -/
def competente17 (e : Entidade17) (d : Despesa17) : Bool :=
  (limite17n1 e).cobre d.valor
  || (d.planoActividadeAprovado && (limite17n2 e).cobre d.valor)
  || (d.planoPlurianualLegal && (limite17n3 e).cobre d.valor)

/-- The plan regimes only add competence: whoever is competent for an expenditure without plan flags stays competent
when flags are set. -/
theorem art17_regimes_acrescem (e : Entidade17) (v : Nat) (p q : Bool)
    (h : competente17 e ⟨v, false, false⟩ = true) : competente17 e ⟨v, p, q⟩ = true := by
  simp [competente17] at h ⊢
  exact Or.inl (Or.inl h)

/-- Order of competence of n.º 1: a lower entity's competence implies the next one's, whatever the plan flags
(directors-general ≤ AAF bodies ≤ ministers ≤ Prime Minister ≤ Council of Ministers). -/
theorem art17_hierarquia_dg_aaf (d : Despesa17) (h : competente17 .dirGeral d = true) :
    competente17 .orgaoMaxAAF d = true := by
  obtain ⟨v, p, q⟩ := d
  cases p <;> cases q <;> simp [competente17, limite17n1, limite17n2, limite17n3, Limite.cobre] at h ⊢ <;> omega

theorem art17_hierarquia_aaf_ministro (d : Despesa17) (h : competente17 .orgaoMaxAAF d = true) :
    competente17 .ministro d = true := by
  obtain ⟨v, p, q⟩ := d
  cases p <;> cases q <;> simp [competente17, limite17n1, limite17n2, limite17n3, Limite.cobre] at h ⊢ <;> omega

theorem art17_hierarquia_ministro_pm (d : Despesa17) (h : competente17 .ministro d = true) :
    competente17 .primeiroMinistro d = true := by
  obtain ⟨v, p, q⟩ := d
  cases p <;> cases q <;> simp [competente17, limite17n1, limite17n2, limite17n3, Limite.cobre] at h ⊢ <;> omega

theorem art17_hierarquia_pm_cm (d : Despesa17) (_h : competente17 .primeiroMinistro d = true) :
    competente17 .conselhoMinistros d = true := by
  simp [competente17, limite17n1, Limite.cobre]

/-- The Council of Ministers is competent for every expenditure. -/
theorem art17_conselho_ministros_sempre (d : Despesa17) : competente17 .conselhoMinistros d = true := by
  simp [competente17, limite17n1, Limite.cobre]

/-- A director-general is competent for 25 000 contos only inside an approved activity plan (or multi-year plan). -/
theorem art17_exemplo_dg_25000 :
    competente17 .dirGeral ⟨25000, false, false⟩ = false ∧
    competente17 .dirGeral ⟨25000, true, false⟩ = true ∧
    competente17 .dirGeral ⟨25000, false, true⟩ = true := by
  decide

/-! ## Article 18 -/

/-- Local-authority entities of art. 18. `orgaosExecutivos` stands for the "conselho de administração das associações
de autarquias locais e o órgão executivo de entidades equiparadas a autarquias locais". -/
inductive Entidade18 where
  | presidenteCamara
  | conselhoAdmServMunicipalizados
  | camaraMunicipal
  | juntaFreguesia
  | orgaosExecutivos
  deriving DecidableEq, Repr

/-- Source: DL 197/1999 [decreto] art. 18 n.º 1 (vigor 2011-04-16). Limit for lease/purchase of goods and services. -/
def limite18n1 : Entidade18 → Limite
  | .presidenteCamara => .ate 30000
  | .conselhoAdmServMunicipalizados => .ate 30000
  | .camaraMunicipal => .semLimite
  | .juntaFreguesia => .semLimite
  | .orgaosExecutivos => .semLimite

/-- Source: DL 197/1999 [decreto] art. 18 n.º 2 (vigor 2011-04-16). Limit for works or repairs by direct administration:
30 000 contos (câmara) or 10 000 contos (junta), which the deliberative assembly may increase (`aumento` is the new
value fixed by the assembly; a lower value cannot reduce the statutory one). -/
def limite18n2 (e : Entidade18) (aumento : Option Nat) : Limite :=
  match e with
  | .camaraMunicipal => .ate (max 30000 (aumento.getD 0))
  | .juntaFreguesia => .ate (max 10000 (aumento.getD 0))
  | _ => .semCompetencia

/-- Source: DL 197/1999 [decreto] art. 18 n.º 1 (vigor 2011-04-16). Competence to authorize an amount of lease/purchase
of goods and services. -/
def competente18n1 (e : Entidade18) (valor : Nat) : Bool := (limite18n1 e).cobre valor

/-- Source: DL 197/1999 [decreto] art. 18 n.º 2 (vigor 2011-04-16). Competence of the câmara or junta to authorize works
or repairs by direct administration. -/
def competente18n2 (e : Entidade18) (aumento : Option Nat) (valor : Nat) : Bool :=
  (limite18n2 e aumento).cobre valor

/-- The assembly can only raise, never lower, the direct-administration limits. -/
theorem art18_n2_aumento_nunca_reduz (e : Entidade18) (a : Option Nat) (v : Nat)
    (h : competente18n2 e none v = true) : competente18n2 e a v = true := by
  cases e <;> cases a <;> simp [competente18n2, limite18n2, Limite.cobre] at h ⊢ <;> omega

/-- A município's câmara is unlimited for goods and services but limited to 30 000 contos (unless raised) for works by
direct administration: the same body, two regimes. -/
theorem art18_camara_dois_regimes :
    competente18n1 .camaraMunicipal 1000000 = true ∧ competente18n2 .camaraMunicipal none 1000000 = false := by
  decide

/-! ## Article 19 -/

/-- Outcome of an authorization requirement. -/
inductive Exigencia where
  /-- The article does not apply to this case (exception or excluded entity). -/
  | naoSujeita
  /-- The article defers to a special regime. -/
  | regimeEspecial
  /-- Authorization of the respective (sector) minister only. -/
  | ministro
  /-- Authorization of the respective minister and the Minister of Finance. -/
  | ministroEFinancas
  deriving DecidableEq, Repr

/-- An insurance expenditure (art. 19). -/
structure Seguro19 where
  /-- Official vehicle insurance limited to compulsory civil liability (n.º 2 a)). -/
  viaturaOficialSoObrigatorio : Bool
  /-- Must be taken abroad by local law or by the holder of the insured right (n.º 2 b)). -/
  impostoNoEstrangeiro : Bool
  /-- Cultural goods and other cases of a special norm (n.º 2 c)). -/
  bemCulturalOuNormaEspecial : Bool
  /-- Other legally compulsory coverages (n.º 2 d)). -/
  coberturaLegalmenteObrigatoria : Bool
  /-- Health insurance (excluded from n.º 3). -/
  saude : Bool
  /-- Charges, in cents. -/
  encargos : Cents
  /-- Period of validity in months. -/
  prazoMeses : Nat
  /-- The contracting entity is one of art. 2 d) or e) (n.º 4). -/
  entidadeArt2de : Bool

/-- Source: DL 197/1999 [decreto] art. 19 n.º 2 (vigor 2026-05-27). Insurance excepted from the prior authorization of
n.º 1. -/
def seguroExcecionado (s : Seguro19) : Bool :=
  s.viaturaOficialSoObrigatorio || s.impostoNoEstrangeiro || s.bemCulturalOuNormaEspecial
  || s.coberturaLegalmenteObrigatoria

/-- Source: DL 197/1999 [decreto] art. 19 n.º 3 (vigor 2026-05-27). Sector ministers may authorize insurance (not health)
whose charges do not exceed 50 000,00 EUR nor one year. -/
def seguroMinistroSetorial (s : Seguro19) : Bool :=
  !s.saude && decide (s.encargos ≤ 5000000) && decide (s.prazoMeses ≤ 12)

/-- Source: DL 197/1999 [decreto] art. 19 n.os 1 a 4 (vigor 2026-05-27). Authorization required for an insurance
expenditure: none for entities of art. 2 d)/e) (n.º 4) or the exceptions of n.º 2; the sector minister alone within
n.º 3; otherwise the minister and the Minister of Finance (n.º 1). -/
def art19 (s : Seguro19) : Exigencia :=
  if s.entidadeArt2de then .naoSujeita
  else if seguroExcecionado s then .naoSujeita
  else if seguroMinistroSetorial s then .ministro
  else .ministroEFinancas

/-- Health insurance never goes to the sector minister alone, whatever the amount; if it is not excepted it needs the
Minister of Finance too. -/
theorem art19_saude_exige_financas (s : Seguro19) (h2 : s.entidadeArt2de = false) (hs : s.saude = true)
    (he : seguroExcecionado s = false) : art19 s = .ministroEFinancas := by
  simp [art19, seguroMinistroSetorial, h2, hs, he]

theorem art19_aux (e : Int) (p : Nat) : (e ≤ 5000000 → 12 < p) ↔ (5000000 < e ∨ 12 < p) := by
  constructor
  · intro h
    by_cases a : e ≤ 5000000
    · exact Or.inr (h a)
    · exact Or.inl (by omega)
  · intro h a
    omega

/-- The Minister of Finance is required exactly when the entity is not art. 2 d)/e), no exception applies and n.º 3 does
not (health, more than 50 000 EUR or more than a year). -/
theorem art19_financas_iff (s : Seguro19) :
    art19 s = .ministroEFinancas ↔
      (s.entidadeArt2de = false ∧ seguroExcecionado s = false ∧
        (s.saude = true ∨ 5000000 < s.encargos ∨ 12 < s.prazoMeses)) := by
  unfold art19 seguroMinistroSetorial
  cases h1 : s.entidadeArt2de <;> cases h2 : seguroExcecionado s <;> cases h3 : s.saude <;>
    simp <;> first | exact art19_aux _ _ | (constructor <;> intro h <;> omega)

/-- Exactly 50 000,00 EUR and exactly one year still go to the sector minister alone. -/
theorem art19_limite_inclusivo (s : Seguro19) (h2 : s.entidadeArt2de = false) (he : seguroExcecionado s = false)
    (hs : s.saude = false) (hc : s.encargos = 5000000) (hp : s.prazoMeses = 12) : art19 s = .ministro := by
  simp [art19, seguroMinistroSetorial, h2, he, hs, hc, hp]

/-! ## Article 20 -/

/-- Source: DL 197/1999 [decreto] art. 20 n.os 1, 2 e 4 (vigor 2011-04-16). Authorization for the lease of real estate to
house State or AAF services: minister if the annual rent (contos) is at most 40 000, minister and Finance above that,
Finance dispensed for property abroad; not applicable to art. 2 d)/e) entities; special regime of DL 228/95 prevails. -/
def art20 (regimeEspecial228 entidadeArt2de imovelNoEstrangeiro : Bool) (rendaAnualContos : Nat) : Exigencia :=
  if entidadeArt2de then .naoSujeita
  else if regimeEspecial228 then .regimeEspecial
  else if rendaAnualContos ≤ 40000 then .ministro
  else if imovelNoEstrangeiro then .ministro
  else .ministroEFinancas

/-- Source: DL 197/1999 [decreto] art. 20 n.º 3 (vigor 2011-04-16). A lease written in a foreign language must be sent
to the service's seat in Portugal together with the official translation. -/
def art20_n3_cumpre (escritoEmEstrangeiro traducaoOficialRemetida : Bool) : Bool :=
  !escritoEmEstrangeiro || traducaoOficialRemetida

/-- n.º 1 a) and b) leave no gap or overlap: at 40 000 contos exactly the minister alone decides; one conto more needs
Finance (inside Portugal). -/
theorem art20_fronteira :
    art20 false false false 40000 = .ministro ∧ art20 false false false 40001 = .ministroEFinancas := by
  decide

/-- Abroad, the Minister of Finance is never needed. -/
theorem art20_estrangeiro_sem_financas (r e : Bool) (renda : Nat) :
    art20 r e true renda ≠ .ministroEFinancas := by
  unfold art20
  cases r <;> cases e <;> by_cases h : renda ≤ 40000 <;> simp [h]

/-! ## Article 21 -/

/-- Source: DL 197/1999 [decreto] art. 21 n.º 1 (vigor 2011-04-16). The initial competence is kept when the cumulative cost
of changes, variants, price revisions and additional contracts (`acrescimo`, contos) does not exceed 10 % of the limit
of the initial competence. -/
def art21_n1 (limiteInicial : Limite) (acrescimo : Nat) : Bool :=
  match limiteInicial with
  | .ate n => decide (10 * acrescimo ≤ n)
  | .semLimite => true
  | .semCompetencia => false

/-- Source: DL 197/1999 [decreto] art. 21 n.os 1 e 2 (vigor 2011-04-16). Whether `quem` may authorize the increase: the
initial authorizer `inicial` if the 10 % holds; otherwise the entity competent under art. 17 for the total amount. -/
def art21_autoriza (inicial quem : Entidade17) (d : Despesa17) (limiteInicial : Limite) (acrescimo : Nat) : Bool :=
  if art21_n1 limiteInicial acrescimo then decide (quem = inicial)
  else competente17 quem { d with valor := d.valor + acrescimo }

/-- Keeping the competence under n.º 1 lets an entity authorize up to 110 % of its limit: an amount within the limit
plus an increase within 10 % of it. -/
theorem art21_ate_110_por_cento (n v a : Nat) (hv : v ≤ n) (ha : 10 * a ≤ n) :
    art21_n1 (.ate n) a = true ∧ 10 * (v + a) ≤ 11 * n := by
  simp [art21_n1]
  omega

/-- Concretely, a director-general (limit 20 000) who authorized 20 000 can authorize 2 000 more, reaching 22 000, which
no director-general could authorize directly. -/
theorem art21_exemplo_dg :
    art21_autoriza .dirGeral .dirGeral ⟨20000, false, false⟩ (.ate 20000) 2000 = true ∧
    competente17 .dirGeral ⟨22000, false, false⟩ = false := by
  decide

/-- An entity without limit never loses competence under n.º 1. -/
theorem art21_sem_limite (a : Nat) : art21_n1 .semLimite a = true := rfl

/-- Above 10 %, the initial entity loses the competence unless it is also competent for the total. -/
theorem art21_excedido (inicial quem : Entidade17) (d : Despesa17) (l : Limite) (a : Nat)
    (h : art21_n1 l a = false) :
    art21_autoriza inicial quem d l a = competente17 quem { d with valor := d.valor + a } := by
  simp [art21_autoriza, h]

/-! ## Article 22 -/

/-- Outcome of art. 22 for the authorization of a multi-year expenditure. -/
inductive Exigencia22 where
  | dispensada
  | portariaConjunta
  | orgaoDeliberativo
  deriving DecidableEq, Repr

/-- Facts about an expenditure for art. 22. -/
structure Despesa22 where
  /-- Charges fall in more than one economic year, or in a year other than that of its realization (n.º 1). -/
  encargoEmVariosAnos : Bool
  /-- Results from legally approved multi-year plans or programmes (n.º 1 a)). -/
  planoPlurianual : Bool
  /-- Largest annual charge in the years following contraction, in cents (n.º 1 b)). -/
  maiorEncargoAnoSeguinte : Cents
  /-- Execution period in months (n.º 1 b)). -/
  prazoExecucaoMeses : Nat
  /-- Days left to the end of the economic year when the act is made (n.º 3). -/
  diasAteFimAnoEconomico : Nat
  /-- Effects begin at the start of the next economic year (n.º 3). -/
  efeitosNoInicioDoAnoSeguinte : Bool
  /-- The expenditure is certain and indispensable (n.º 3 a)). -/
  despesaCertaIndispensavel : Bool
  /-- Charges incurred, in cents (n.º 3 b)). -/
  encargosContraidos : Cents
  /-- Allocation for expenditure of the same nature in the budget of the year of award, in cents (n.º 3 b)). -/
  verbaConsignada : Cents
  /-- Declaration that the draft budget includes the adequate item (n.º 3 c)). -/
  declaracaoVerbaInscrita : Bool
  /-- Unforeseen or extra supplies whose initial contract had the portaria (n.º 5). -/
  adicionalComPortariaInicial : Bool
  /-- New charges have cabimento in the budget in force at the date of the addition (n.º 5). -/
  cabimentoNoOrcamentoEmVigor : Bool
  /-- Contract type excepted by joint despacho (n.º 7). -/
  excecionadoPorDespachoConjunto : Bool
  /-- The contracting entity is one of art. 2 d)/e) (n.º 6). -/
  entidadeArt2de : Bool

/-- Source: DL 197/1999 [decreto] art. 22 n.º 1 b) (vigor 2025-03-11). Charges within 500 000,00 EUR in each following
year and an execution period of three years (at most 36 months). -/
def isencao22_n1b (d : Despesa22) : Bool :=
  decide (d.maiorEncargoAnoSeguinte ≤ 50000000) && decide (d.prazoExecucaoMeses ≤ 36)

/-- Source: DL 197/1999 [decreto] art. 22 n.os 3 e 4 (vigor 2025-03-11). End-of-year awards within the last 60 days,
effects from the next year, certain and indispensable expense, charges within two twelfths of the allocation, and the
declaration of budget inscription. -/
def isencao22_n3 (d : Despesa22) : Bool :=
  decide (d.diasAteFimAnoEconomico ≤ 60) && d.efeitosNoInicioDoAnoSeguinte && d.despesaCertaIndispensavel
  && decide (12 * d.encargosContraidos ≤ 2 * d.verbaConsignada) && d.declaracaoVerbaInscrita

/-- Source: DL 197/1999 [decreto] art. 22 n.º 5 (vigor 2025-03-11). Additional expenditure on a contract that had the
portaria needs no new portaria (the authority is that of art. 21). -/
def isencao22_n5 (d : Despesa22) : Bool := d.adicionalComPortariaInicial && d.cabimentoNoOrcamentoEmVigor

/-- Source: DL 197/1999 [decreto] art. 22 n.os 1, 3, 5, 6 e 7 (vigor 2025-03-11). What authorization the opening of the
procedure needs: none if there are no multi-year charges or an exemption applies (n.º 1 a), b); n.os 3, 5, 7); a joint
portaria otherwise, replaced by the deliberative body's authorization for art. 2 d)/e) entities. -/
def art22 (d : Despesa22) : Exigencia22 :=
  if !d.encargoEmVariosAnos then .dispensada
  else if d.planoPlurianual || isencao22_n1b d || isencao22_n3 d || isencao22_n5 d
      || d.excecionadoPorDespachoConjunto then .dispensada
  else if d.entidadeArt2de then .orgaoDeliberativo
  else .portariaConjunta

/-- Source: DL 197/1999 [decreto] art. 22 n.º 2 (vigor 2025-03-11). The contract and the portaria must fix a maximum
charge for each economic year: every year of the plan has a ceiling. -/
def art22_n2_cumpre (tetosPorAno : List (Option Cents)) : Bool := tetosPorAno.all Option.isSome

/-- The portaria is needed only for multi-year charges outside every exemption, and never for art. 2 d)/e) entities,
which need the deliberative body's authorization instead. -/
theorem art22_portaria_iff (d : Despesa22) :
    art22 d = .portariaConjunta ↔
      (d.encargoEmVariosAnos = true ∧ d.planoPlurianual = false ∧ isencao22_n1b d = false ∧ isencao22_n3 d = false
        ∧ isencao22_n5 d = false ∧ d.excecionadoPorDespachoConjunto = false ∧ d.entidadeArt2de = false) := by
  unfold art22
  cases d.encargoEmVariosAnos <;> cases d.planoPlurianual <;> cases isencao22_n1b d <;> cases isencao22_n3 d <;>
    cases isencao22_n5 d <;> cases d.excecionadoPorDespachoConjunto <;> cases d.entidadeArt2de <;> simp

/-- The n.º 1 b) exemption has no hole at the edge: 500 000,00 EUR and 36 months exactly are exempt; one cent or one month
more is not (on that ground). -/
theorem art22_n1b_fronteira (d : Despesa22) (h1 : d.maiorEncargoAnoSeguinte = 50000000) (h2 : d.prazoExecucaoMeses = 36) :
    isencao22_n1b d = true := by
  simp [isencao22_n1b, h1, h2]

theorem art22_n1b_excedido (d : Despesa22) (h : d.maiorEncargoAnoSeguinte = 50000001 ∨ d.prazoExecucaoMeses = 37) :
    isencao22_n1b d = false := by
  rcases h with h | h <;> simp [isencao22_n1b, h]

/-- The two-twelfths condition of n.º 3 b) means the charges are at most one sixth of the allocation. -/
theorem art22_n3_um_sexto (d : Despesa22) (h : isencao22_n3 d = true) : 6 * d.encargosContraidos ≤ d.verbaConsignada := by
  simp only [isencao22_n3, Bool.and_eq_true, decide_eq_true_eq] at h
  have h4 : (12 : Int) * d.encargosContraidos ≤ 2 * d.verbaConsignada := h.1.2
  clear h
  show (6 : Int) * d.encargosContraidos ≤ d.verbaConsignada
  omega

/-! ## Articles 23 and 24: estimating the global value -/

/-- Source: DL 197/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Value of a goods contract: units to acquire times the
unit price. -/
def art23_n1 (unidades : Nat) (precoUnitario : Cents) : Cents := unidades * precoUnitario

/-- Basis for continuous supply contracts (art. 23 n.º 2). -/
inductive Base23 where
  /-- a) units expected over the execution period, or over the first 12 months if the period is longer. -/
  | previsto
  /-- b) units of similar goods acquired in the previous 12 months or economic year. -/
  | historico
  deriving DecidableEq, Repr

/-- Source: DL 197/1999 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Value of a continuous supply contract under the chosen
basis. -/
def art23_n2 (b : Base23) (prazoMeses : Nat) (unidadesPrevistasNoPrazo unidadesPrevistasPrimeiros12m
    unidadesAdquiridasAnterior : Nat) (precoUnitario : Cents) : Cents :=
  match b with
  | .previsto => (if 12 < prazoMeses then unidadesPrevistasPrimeiros12m else unidadesPrevistasNoPrazo) * precoUnitario
  | .historico => unidadesAdquiridasAnterior * precoUnitario

/-- A lease contract for art. 23 n.º 3. -/
inductive Locacao23 where
  /-- Fixed duration: the instalments (cents) and the residual value, if any. -/
  | duracaoFixa (prestacoes : List Cents) (valorResidual : Option Cents)
  /-- Indeterminate or indeterminable duration: the monthly instalment. -/
  | duracaoIndeterminada (prestacaoMensal : Cents)

/-- Source: DL 197/1999 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Estimated global value of a lease: total instalments
plus residual value for a fixed duration; monthly instalment times 48 otherwise. -/
def art23_n3 : Locacao23 → Cents
  | .duracaoFixa ps r => ps.foldl (· + ·) 0 + r.getD 0
  | .duracaoIndeterminada m => m * 48

/-- Source: DL 197/1999 [decreto] art. 23 n.º 4 (vigor 1900-01-01). When options are expressly foreseen, the basis is the
maximum possible total including the options (`opcoesMaximas`, cents). -/
def art23_n4 (comOpcoes : Bool) (valorBase opcoesMaximas : Cents) : Cents :=
  if comOpcoes then valorBase + opcoesMaximas else valorBase

/-- A service contract for art. 24 n.º 1. -/
inductive Servico24 where
  /-- a) insurance: the premium to be paid. -/
  | seguros (premio : Cents)
  /-- b) banking and other financial services: fees, commissions, interest or other remuneration. -/
  | financeiros (remuneracoes : List Cents)
  /-- c) design services: fees or commissions. -/
  | concepcao (honorariosOuComissoes : List Cents)

/-- Source: DL 197/1999 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Estimated global value of a service contract by kind of
service. -/
def art24_n1 : Servico24 → Cents
  | .seguros p => p
  | .financeiros rs => rs.foldl (· + ·) 0
  | .concepcao hs => hs.foldl (· + ·) 0

/-- Source: DL 197/1999 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Contract without a total price: for a fixed duration
of at most 48 months, the total value over its term; for a longer or indeterminate duration, the monthly value times 48. -/
def art24_n2 (prazoMeses : Option Nat) (valorTotalNaVigencia valorMensal : Cents) : Cents :=
  match prazoMeses with
  | some p => if p ≤ 48 then valorTotalNaVigencia else valorMensal * 48
  | none => valorMensal * 48

/-- Basis for recurring or renewable service contracts (art. 24 n.º 3). -/
inductive Base24 where
  /-- a) value of similar contracts in the economic year or previous 12 months, corrected for foreseeable changes in
  the following 12 months (`correcao` may be negative). -/
  | semelhantes (valorSemelhantes correcao : Cents)
  /-- b) estimated value over the 12 months after the first performance, or over the term if it exceeds 12 months. -/
  | futuro (vigenciaMeses : Nat) (valorEstimado12Meses valorEstimadoVigencia : Cents)

/-- Source: DL 197/1999 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Value of a recurring or renewable service contract
under the chosen basis. -/
def art24_n3 : Base24 → Cents
  | .semelhantes v c => v + c
  | .futuro m v12 vv => if 12 < m then vv else v12

/-- Source: DL 197/1999 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Options expressly foreseen: the basis is the maximum
possible total including the options. -/
def art24_n4 (comOpcoes : Bool) (valorBase opcoesMaximas : Cents) : Cents :=
  if comOpcoes then valorBase + opcoesMaximas else valorBase

/-- A fixed contract longer than 48 months with a constant monthly value is estimated at 48 months only: the estimate is
below the contract's real total value (`mensal * p`) as soon as the term exceeds 48 months. -/
theorem art24_n2_limitado_a_48_meses (p : Nat) (m : Cents) (hm : 0 < m) (hp : 48 < p) :
    art24_n2 (some p) (m * p) m < m * p := by
  simp only [art24_n2]
  rw [if_neg (by omega)]
  have : (48 : Int) < p := by exact_mod_cast hp
  exact Int.mul_lt_mul_of_pos_left this hm

/-- Up to 48 months the estimate is the real total. -/
theorem art24_n2_ate_48 (p : Nat) (hp : p ≤ 48) (t m : Cents) : art24_n2 (some p) t m = t := by
  simp [art24_n2, hp]

/-- For an indeterminate duration both articles use the same 48-month rule (lease, art. 23 n.º 3 b), and service,
art. 24 n.º 2 b)). -/
theorem art23_art24_48_meses (m : Cents) : art23_n3 (.duracaoIndeterminada m) = art24_n2 none 0 m := rfl

/-- Options never lower the estimate when their maximum is non-negative. -/
theorem art23_n4_nao_reduz (c : Bool) (v o : Cents) (ho : 0 ≤ o) : v ≤ art23_n4 c v o := by
  unfold art23_n4
  split
  · exact Int.le_add_of_nonneg_right ho
  · exact Int.le_refl v

/-! ## Article 25 -/

/-- Source: DL 197/1999 [decreto] art. 25 n.º 1 (vigor 1900-01-01). The value that counts for the regime applicable to each
lot of identical or homogeneous goods or services is the sum of the estimated values of all lots. -/
def art25_n1 (lotes : List Cents) : Cents := lotes.foldl (· + ·) 0

/-- Source: DL 197/1999 [decreto] art. 25 n.º 2 (vigor 1900-01-01). For services by lots, lot `v` is dispensed from
chapter XIII when its estimated value is below 80 000 EUR and the lots below that limit together do not exceed 20 % of
the value of all lots. -/
def art25_n2_dispensado (lotes : List Cents) (v : Cents) : Bool :=
  decide (v < 8000000) &&
    decide (5 * ((lotes.filter (· < 8000000)).foldl (· + ·) 0) ≤ lotes.foldl (· + ·) 0)

/-- A lot of exactly 80 000 EUR is never dispensed (the limit is exclusive). -/
theorem art25_n2_limite_exclusivo (lotes : List Cents) : art25_n2_dispensado lotes 8000000 = false := by
  simp [art25_n2_dispensado]

/-- Example: lots of 79 999, 1 000 000 and 500 000 EUR: the small lot is dispensed (it is far below 20 %); with two lots
of 79 999 EUR only, it is not (the small lots are 100 % of the total). -/
theorem art25_n2_exemplos :
    art25_n2_dispensado [7999900, 100000000, 50000000] 7999900 = true ∧
    art25_n2_dispensado [7999900, 7999900] 7999900 = false := by
  decide

/-! ## Article 29 -/

/-- Delegating bodies of art. 29 n.º 2. -/
inductive Delegante29 where
  | camaraMunicipal
  | juntaFreguesia
  | conselhoAdmServMunicipalizados
  deriving DecidableEq, Repr

/-- Source: DL 197/1999 [decreto] art. 29 n.º 2 (vigor 2011-04-16). Ceiling (contos) of the competences that may be
delegated in the respective president: 150 000, 20 000 and 50 000. -/
def limiteDelegacaoPresidente : Delegante29 → Nat
  | .camaraMunicipal => 150000
  | .juntaFreguesia => 20000
  | .conselhoAdmServMunicipalizados => 50000

/-- Source: DL 197/1999 [decreto] art. 29 n.º 2 (vigor 2011-04-16). Whether the authorization of an amount may be
delegated in the president of the body. -/
def art29_n2_delegavel (d : Delegante29) (valor : Nat) : Bool := decide (valor ≤ limiteDelegacaoPresidente d)

/-- Source: DL 197/1999 [decreto] art. 29 n.º 3 (vigor 2011-04-16). Whether the authorization of an amount may be
delegated in municipal managers (up to 10 000 contos). -/
def art29_n3_delegavel (valor : Nat) : Bool := decide (valor ≤ 10000)

/-- Source: DL 197/1999 [decreto] art. 29 n.º 1 (vigor 2011-04-16). The câmara's competences may be delegated in the board
of the municipalized services only within the latter's attributions. -/
def art29_n1_delegavel (noAmbitoDasAtribuicoes : Bool) : Bool := noAmbitoDasAtribuicoes

/-- The ceiling of delegation to the president of the câmara (150 000 contos) is five times the president's own
competence under art. 18 n.º 1 a) (30 000 contos), and a municipal manager's ceiling is below every president's. -/
theorem art29_delegacao_presidente_camara_acima_da_competencia_propria :
    limite18n1 .presidenteCamara = .ate 30000 ∧ limiteDelegacaoPresidente .camaraMunicipal = 5 * 30000 ∧
    (∀ d, 10000 ≤ limiteDelegacaoPresidente d) := by
  refine ⟨rfl, rfl, ?_⟩
  intro d
  cases d <;> decide

/-- Delegation to a municipal manager is covered by delegation to any president (and not conversely). -/
theorem art29_n3_dentro_n2 (d : Delegante29) (v : Nat) (h : art29_n3_delegavel v = true) :
    art29_n2_delegavel d v = true := by
  cases d <;> simp [art29_n3_delegavel, art29_n2_delegavel, limiteDelegacaoPresidente] at h ⊢ <;> omega

end Law.Acts.DL_197_1999.P001
