import Law.Common
import Law.Prazos.Counting

/-!
# Lei 82-B/2014 (Orçamento do Estado para 2015), arts. 48, 51, 52, 62 and 65, batch 002

The other articles of the batch (55, 57, 61, 63, 64, 66, 70, 74, 75, 78, 79, 80, 83, 84 and 85)
are in `Law/Acts/Lei_82_B_2014/P009.lean` (batch 009).

## Articles formalized (Lei 82-B/2014 [corpo])
* art. 48 (order of recruitment, 2015 bar on candidacies, exception for scarce graduate careers).
* art. 51 (exceptional extension of mobility to 2015-12-31).
* art. 52 (notaries: one extension of the leave by two years; rule on the exercise pay).
* art. 62 (staff spending of the local administration: limits of n.os 2 to 4, what does not count,
  cut of the transfers).
* art. 65 (recruitment by local authorities above the debt limit: bar, authorisation, nullity).

## Modelling choices and readings
* "Durante o ano de 2015", "no ano de 2015": the date falls in calendar year 2015. The law entered
  into force on 2015-01-01 (art. 261 n.º 1).
* Facts left to judgment ("imprescindível") and facts defined in other acts (the situations of
  art. 58 n.º 1 a) and b), the limit of art. 52 and the excepted debts of art. 84 of Lei 73/2013)
  are inputs.
* Art. 48 n.º 1 c): "com avaliação não inferior a 14 valores" qualifies the trainees only; holders
  of a fixed-term public employment bond rank in c) whatever their grade. The order is a rank (1 =
  first); the preferences "legalmente estabelecidas" come before and are not modelled.
* Art. 48 n.º 2 bars the candidacy, so it does not ask whether the candidate was approved.
* Art. 51: n.º 1 is for the situations that exist when the law enters into force and reach their
  limit in 2015. N.º 2 is for those that ended on 2014-12-31, the day before, and does not ask
  that they still exist.
* Art. 52 n.º 1: "uma única prorrogação" is read as one extension by this article. An earlier one,
  by art. 55 of Lei 66-B/2012, does not exclude it, because the article counts the leave under
  that art. 55 among those it extends. The other reading, one extension in all, would leave out
  that reference. The leave must still be running on the day of the request ("de que beneficiam").
  It is a duration, so its end does not move to a working day.
* Art. 62 n.º 2: "aumentar" is read against the spending of 2014.
* Art. 62 n.º 4: "margem disponível" is read as the distance from the spending of 2014 to 35 % of
  the average revenue, as in art. 52 n.º 3 b) of Lei 73/2013 (distance to the limit). It is
  measured on the staff spending plus the acquisitions of services from natural persons ("aquelas
  despesas"). N.º 4 is a permission: a municipality that does not increase its staff spending
  complies, whatever it spends on those services. "Os últimos três exercícios" are chosen by the
  caller, who gives the sum of the revenue.
* Art. 62 n.º 3: the amount that would result from complying in 2014 with art. 62 of Lei 83-C/2013
  is a further cap, on top of n.º 2 or n.º 4. The other reading, in which n.º 4 also lifts this
  cap, is not used.
* Art. 62: amounts are exact, in units of 1/300 cent (one third of a sum of revenues, times 7 %).
* Art. 65 n.º 1: a municipality protected by art. 84 of Lei 73/2013 is out ("sem prejuízo do
  disposto no artigo 84.º"). Whether it is protected is an input; that art. 84 n.º 1 asks that it
  met the debt limits when that law entered into force, and passed them only by excepted debts.

## Findings
None.

## Observations that are not findings
* Art. 62 n.º 1 does not narrow art. 65: a debt above the limit of art. 52 of Lei 73/2013 is the
  situation of art. 58 n.º 1 a) of that law, so whoever is caught by art. 65 n.º 1 passes the
  gate.
* Art. 62 n.º 4 never lets the spending reach 35 % of the average revenue
  (`limite_n4_abaixo_de_35pc`).
* Art. 65 n.º 6 takes from the needs in education the requirement of art. 47 n.º 2 b) and the
  nullity of n.º 5, but not the authorisation: a hiring without it breaches the article and is not
  null by it (`educacao_sem_autorizacao_nao_e_nula`).
* Later budgets have rules of their own for the years after: mobility in Lei 7-A/2016 art. 23,
  Lei 114/2017 art. 26 and Lei 71/2018 art. 20; the notaries in Lei 7-A/2016 art. 24.

## Left out
Art. 48 n.º 4 and art. 65 n.º 7 (precedence over other rules); the contents of Portaria 1448/2001
(art. 52 n.º 2), which is not in the DB.
-/

namespace Law.Acts.Lei_82_B_2014.P002

open Law

/-! ## Helpers -/

/-- The date falls in calendar year 2015. -/
def em2015 (d : Date) : Bool := decide (d.y = 2015)

/-! ## Art. 48 — priority in recruitment -/

/-- A candidate in a procedure of art. 30 n.os 4 to 6 LGTFP. -/
structure Candidato where
  aprovado : Bool
  vinculoIndeterminadoPrevio : Bool
  vinculoTermo : Bool
  estagiarioPEPAC : Bool
  notaEstagio : Nat
  direitoCandidaturaExclusiva : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Rank of an approved candidate: 1 with permanent public
bond (a), 2 without it but with the statutory right of exclusive candidacy (b), 3 fixed-term bond or trainee with at least
14 valores (c), 4 the rest (d); `none` if not approved. -/
def ordemRecrutamento (c : Candidato) : Option Nat :=
  if !c.aprovado then none
  else if c.vinculoIndeterminadoPrevio then some 1
  else if c.direitoCandidaturaExclusiva then some 2
  else if c.vinculoTermo || (c.estagiarioPEPAC && 14 ≤ c.notaEstagio) then some 3
  else some 4

/-- Source: Lei 82-B/2014 [corpo] art. 48 n.º 3 (vigor 1900-01-01). The order of n.º 1 applies to procedures of art. 30 n.os 4 to
6 LGTFP, except careers requiring a degree where a manifest shortage was recognised by despacho. -/
def aplicaOrdemN1 (procedimentoArt30 exigeLicenciatura carenciaReconhecida : Bool) : Bool :=
  procedimentoArt30 && !(exigeLicenciatura && carenciaReconhecida)

/-- Source: Lei 82-B/2014 [corpo] art. 48 n.º 2 (vigor 1900-01-01). In 2015 a candidate of n.º 1
b) may not apply to a procedure exclusively for holders of a permanent public bond, unless art. 30
of the RIPSM or art. 62 n.º 8 of Lei 50/2012 (`outraDisposicaoAplicavel`) applies. Only the bar of
n.º 2: whoever never had the right to apply is kept out by the procedure itself. -/
def candidaturaVedada (c : Candidato) (data : Date)
    (procedimentoExclusivoVinculados outraDisposicaoAplicavel : Bool) : Bool :=
  !outraDisposicaoAplicavel && procedimentoExclusivoVinculados && em2015 data &&
    !c.vinculoIndeterminadoPrevio && c.direitoCandidaturaExclusiva

/-- A candidate not approved in anything is already barred. -/
example :
    candidaturaVedada ⟨false, false, false, false, 0, true⟩ ⟨2015, 3, 10⟩ true false = true := by
  decide

/-- A candidate with a permanent public bond ranks first. -/
theorem art48_vinculado_primeiro (c : Candidato) (ha : c.aprovado = true) (hv : c.vinculoIndeterminadoPrevio = true) :
    ordemRecrutamento c = some 1 := by
  simp [ordemRecrutamento, ha, hv]

/-- The grade of 14 is a cliff for a trainee with no other title: 14 ranks 3, 13 ranks 4. -/
theorem art48_nota_14 (c : Candidato) (ha : c.aprovado = true) (hv : c.vinculoIndeterminadoPrevio = false)
    (hd : c.direitoCandidaturaExclusiva = false) (ht : c.vinculoTermo = false) (he : c.estagiarioPEPAC = true) :
    ordemRecrutamento c = if 14 ≤ c.notaEstagio then some 3 else some 4 := by
  simp [ordemRecrutamento, ha, hv, hd, ht, he]

/-- Whoever is approved has a rank between 1 and 4. -/
theorem art48_ordem_limitada (c : Candidato) (n : Nat) (h : ordemRecrutamento c = some n) : 1 ≤ n ∧ n ≤ 4 := by
  have key : ∀ k : Nat, some k = some n → 1 ≤ k → k ≤ 4 → 1 ≤ n ∧ n ≤ 4 := by
    intro k hk h1 h4
    injection hk with hk
    omega
  unfold ordemRecrutamento at h
  by_cases h0 : (!c.aprovado) = true
  · rw [if_pos h0] at h; cases h
  rw [if_neg h0] at h
  by_cases h1 : c.vinculoIndeterminadoPrevio = true
  · rw [if_pos h1] at h; exact key 1 h (by omega) (by omega)
  rw [if_neg h1] at h
  by_cases h2 : c.direitoCandidaturaExclusiva = true
  · rw [if_pos h2] at h; exact key 2 h (by omega) (by omega)
  rw [if_neg h2] at h
  by_cases h3 : (c.vinculoTermo || (c.estagiarioPEPAC && decide (14 ≤ c.notaEstagio))) = true
  · rw [if_pos h3] at h; exact key 3 h (by omega) (by omega)
  rw [if_neg h3] at h
  exact key 4 h (by omega) (by omega)

/-! ## Art. 51 — duration of mobility -/

/-- Who gives the opinion of n.os 3 and 4. -/
inductive Orgao | membrosGovernoFinancasAP | orgaoExecutivoAutarquia
  deriving DecidableEq, Repr

/-- A mobility situation. -/
structure Mobilidade where
  fimLimite : Date
  existiaNaEntradaEmVigor : Bool
  acordoPartes : Bool
  cedenciaInteressePublico : Bool
  parecerFavoravel : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.os 1 and 2 (vigor 1900-01-01). Situations that exist
at the entry into force and reach their maximum limit in 2015 (n.º 1), or that ended on 2014-12-31
(n.º 2). -/
def mobilidadeAbrangida (m : Mobilidade) : Bool :=
  (m.existiaNaEntradaEmVigor && em2015 m.fimLimite) || decide (m.fimLimite = ⟨2014, 12, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 3 (vigor 1900-01-01). The extension needs the agreement of the parties and, for a
cedência de interesse público, the favourable opinion of the finance and public administration members of the Government. -/
def prorrogacaoPermitida (m : Mobilidade) : Bool :=
  mobilidadeAbrangida m && m.acordoPartes && (!m.cedenciaInteressePublico || m.parecerFavoravel)

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 4 (vigor 1900-01-01). In local authorities the opinion is given by the executive
body. -/
def orgaoDoParecer (autarquiaLocal : Bool) : Orgao :=
  if autarquiaLocal then Orgao.orgaoExecutivoAutarquia else Orgao.membrosGovernoFinancasAP

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.os 1 and 2 (vigor 1900-01-01). The new limit:
2015-12-31 if the extension is permitted, otherwise unchanged. -/
def novoLimiteMobilidade (m : Mobilidade) : Date :=
  if prorrogacaoPermitida m then ⟨2015, 12, 31⟩ else m.fimLimite

/-- A mobility that ended on 2014-12-31 no longer exists on 2015-01-01 and may still be extended
(n.º 2). -/
theorem mobilidade_finda_em_2014_prorrogavel :
    novoLimiteMobilidade ⟨⟨2014, 12, 31⟩, false, true, false, false⟩ = ⟨2015, 12, 31⟩ := by
  decide

/-! ## Art. 52 — registries and notaries -/

/-- The unpaid leave of a notary or of an officer of the notaries on the day of the request. -/
structure LicencaNotariado where
  /-- Under art. 107 n.º 4 or 108 n.º 2 of the Estatuto do Notariado, as extended by earlier laws.
  -/
  abrangida : Bool
  /-- Last day of its maximum duration, with the earlier extensions. -/
  limite : Date
  /-- Already extended by this article. -/
  prorrogadaPorEsteArtigo : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 52 n.º 1 (vigor 1900-01-01). The extension is granted to
whoever requests it in 2015 while on leave, and only once. -/
def prorrogacaoLicencaConcedida (l : LicencaNotariado) (pedido : Date) : Bool :=
  l.abrangida && !l.prorrogadaPorEsteArtigo && em2015 pedido && decide (pedido ≤ l.limite)

/-- Source: Lei 82-B/2014 [corpo] art. 52 n.º 1 (vigor 1900-01-01). Last day of the leave after a
request: two more years if the extension is granted, otherwise unchanged. -/
def limiteLicencaAposPedido (l : LicencaNotariado) (pedido : Date) : Date :=
  if prorrogacaoLicencaConcedida l pedido then Law.Prazos.addMonths l.limite 24 else l.limite

/-- The request may be made on the last day of the leave, and not on the day after. -/
example :
    limiteLicencaAposPedido ⟨true, ⟨2015, 6, 30⟩, false⟩ ⟨2015, 6, 30⟩ = ⟨2017, 6, 30⟩ ∧
    limiteLicencaAposPedido ⟨true, ⟨2015, 6, 30⟩, false⟩ ⟨2015, 7, 1⟩ = ⟨2015, 6, 30⟩ := by
  decide

/-- Source: Lei 82-B/2014 [corpo] art. 52 n.º 2 (vigor 1900-01-01). Whether the exercise pay of a
worker follows the rules of Portaria 1448/2001 on day `dia`: the careers of registrars, notaries
and officers of the registries and notaries, until their pay system is revised (`revisao`, if it
already happened). -/
def aplicaPortaria1448 (carreiraRegistosNotariado : Bool) (revisao : Option Date)
    (dia : Date) : Bool :=
  carreiraRegistosNotariado && decide ((⟨2015, 1, 1⟩ : Date) ≤ dia) &&
    (match revisao with
    | some r => decide (dia < r)
    | none => true)

/-! ## Art. 62 — staff spending of the local administration -/

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Arts. 47, 63 and 65 apply to a
municipality only in one of the situations of art. 58 n.º 1 a) and b) of Lei 73/2013. -/
def aplicaArts47e63e65 (situacaoA situacaoB : Bool) : Bool := situacaoA || situacaoB

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Who may not increase the staff
spending in 2015: the municipalities out of those two situations and every other entity of the
local administration. -/
def sujeitaAoLimiteDespesa (municipio situacaoA situacaoB : Bool) : Bool :=
  !municipio || !(situacaoA || situacaoB)

/-- The accounts that art. 62 compares, in cents. -/
structure ContasPessoal where
  pessoal2014 : Cents
  /-- Acquisitions of services from natural persons in 2014. -/
  aquisicoes2014 : Cents
  /-- Sum, not average, of the net current revenue collected in the last three financial years. -/
  receitaTresExercicios : Cents
  /-- N.º 3: for an entity that did not comply in 2014, the spending that compliance would have
  given. -/
  despesaSeCumprisse2014 : Option Cents
  pessoal2015 : Cents
  aquisicoes2015 : Cents
  /-- Increases in the staff spending of 2015 that come from the facts of n.º 5 a) to d). -/
  aumentosN5 : Cents
  /-- N.º 7: net effect on the spending of 2015 of staff moved under delegation agreements. -/
  efeitoDelegacoes : Cents

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.os 5 and 7 (vigor 1900-01-01). The staff spending of
2015 that counts for the limits. -/
def pessoalRelevante2015 (c : ContasPessoal) : Cents :=
  c.pessoal2015 - c.aumentosN5 - c.efeitoDelegacoes

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 4 (vigor 1900-01-01). Spending of 2014 measured by
n.º 4: staff and the services acquired from natural persons. -/
def despesaN4 (c : ContasPessoal) : Cents := c.pessoal2014 + c.aquisicoes2014

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 4 (vigor 1900-01-01). The spending of 2014 is below
35 % of the average revenue of the three years (both sides times 60). -/
def abaixoDe35pc (c : ContasPessoal) : Bool :=
  decide (60 * despesaN4 c < 7 * c.receitaTresExercicios)

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 4 (vigor 1900-01-01). Limit for 2015, in 1/300 cent:
the spending of 2014 plus 20 % of the margin up to 35 % of the average revenue. -/
def limiteN4 (c : ContasPessoal) : Int :=
  300 * despesaN4 c + (7 * c.receitaTresExercicios - 60 * despesaN4 c)

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.os 2 and 4 (vigor 1900-01-01). Distance, in 1/300
cent, from the spending of 2015 to the limit (negative below it). Where n.º 4 applies, the more
favourable of the two. -/
def distanciaAoLimite (municipio : Bool) (c : ContasPessoal) : Int :=
  let semAumento := 300 * (pessoalRelevante2015 c - c.pessoal2014)
  if municipio && abaixoDe35pc c then
    min semAumento (300 * (pessoalRelevante2015 c + c.aquisicoes2015) - limiteN4 c)
  else semAumento

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.os 2 to 5 and 7 (vigor 1900-01-01). Excess over the
limits, in 1/300 cent, for an entity subject to them; zero if it complies. -/
def excessoDespesa (municipio : Bool) (c : ContasPessoal) : Int :=
  match c.despesaSeCumprisse2014 with
  | some teto => max 0 (max (distanciaAoLimite municipio c) (300 * (pessoalRelevante2015 c - teto)))
  | none => max 0 (distanciaAoLimite municipio c)

/-- Source: Lei 82-B/2014 [corpo] art. 62 n.º 6 (vigor 1900-01-01). Cut of the transfers of the
State budget (with the share in the IRS), in 1/300 cent: the excess, up to 20 % of the transfers.
-/
def reducaoTransferencias (municipio situacaoA situacaoB : Bool) (c : ContasPessoal)
    (transferencias : Cents) : Int :=
  if sujeitaAoLimiteDespesa municipio situacaoA situacaoB then
    min (excessoDespesa municipio c) (60 * transferencias)
  else 0

/-- The limit of n.º 4 is above the spending of 2014 and still below 35 % of the average revenue. -/
theorem limite_n4_abaixo_de_35pc (c : ContasPessoal) (h : abaixoDe35pc c = true) :
    300 * despesaN4 c < limiteN4 c ∧ limiteN4 c < 35 * c.receitaTresExercicios := by
  have h' : 60 * despesaN4 c < 7 * c.receitaTresExercicios := of_decide_eq_true h
  simp only [limiteN4, Cents] at *
  omega

/-- An entity that complied in 2014 and does not increase the staff spending that counts has no
excess. -/
theorem sem_aumento_sem_excesso (m : Bool) (c : ContasPessoal)
    (ht : c.despesaSeCumprisse2014 = none) (h : pessoalRelevante2015 c ≤ c.pessoal2014) :
    excessoDespesa m c = 0 := by
  have hd : distanciaAoLimite m c ≤ 300 * (pessoalRelevante2015 c - c.pessoal2014) := by
    unfold distanciaAoLimite
    dsimp only
    split
    · exact Int.min_le_left _ _
    · exact Int.le_refl _
  have h0 : 300 * (pessoalRelevante2015 c - c.pessoal2014) ≤ 0 :=
    Int.mul_nonpos_of_nonneg_of_nonpos (by decide) (Int.sub_nonpos_of_le h)
  simp only [excessoDespesa, ht]
  exact Int.max_eq_left (Int.le_trans hd h0)

/-- The cap of n.º 3 binds even an entity that stays at the spending of 2014, or within n.º 4. -/
theorem teto_n3_acresce (m : Bool) (c : ContasPessoal) (teto : Cents)
    (ht : c.despesaSeCumprisse2014 = some teto) (h : teto < pessoalRelevante2015 c) :
    0 < excessoDespesa m c := by
  simp only [excessoDespesa, ht]
  have h1 : 0 < 300 * (pessoalRelevante2015 c - teto) :=
    Int.mul_pos (by decide) (Int.sub_pos_of_lt h)
  exact Int.lt_of_lt_of_le h1 (Int.le_trans (Int.le_max_right _ _) (Int.le_max_right _ _))

/-! ## Art. 65 — recruitment by local authorities above the debt limit -/

/-- The conditions of n.º 2. -/
structure RequisitosAutorizacao where
  /-- An exceptional situation, duly justified (n.º 2, opening words). -/
  situacaoExcecionalFundamentada : Bool
  /-- Art. 47 n.º 2 b): no one with a bond, in requalification or by mobility can fill the posts. -/
  semAlternativaDePessoal : Bool
  /-- Art. 47 n.º 2 d): the duties of information of Lei 57/2011 are met. -/
  deveresInformacao : Bool
  /-- N.º 2 a). -/
  imprescindivel : Bool
  /-- N.os 2 b) and 4: the cost is in the budget, and this was shown to the two members of the
  Government. -/
  encargosDemonstrados : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 65 n.º 1 (vigor 1900-01-01). The procedures that n.º 1
bars: for a permanent or fixed-term public bond, open to candidates without a previous permanent
one, in an authority whose total debt is above the limit of Lei 73/2013. `protegidaPeloArt84`: it
met the limits when that law entered into force, and is above only by excepted debts.

`carreiraDoN1`: the post is «para carreira geral ou especial e carreiras que ainda não tenham sido
objeto de extinção, de revisão ou de decisão de subsistência». -/
def concursoVedado (dividaAcimaDoLimite protegidaPeloArt84 carreiraDoN1 abertoASemVinculo : Bool) :
    Bool :=
  dividaAcimaDoLimite && !protegidaPeloArt84 && carreiraDoN1 && abertoASemVinculo

/-- Source: Lei 82-B/2014 [corpo] art. 65 n.os 2, 4 and 6 (vigor 1900-01-01). The requirements for
the authorisation, in an exceptional situation; needs that come from competences transferred in
education do without art. 47 n.º 2 b), but not without that situation. -/
def requisitosCumpridos (educacao : Bool) (r : RequisitosAutorizacao) : Bool :=
  r.situacaoExcecionalFundamentada && (educacao || r.semAlternativaDePessoal) &&
    r.deveresInformacao && r.imprescindivel && r.encargosDemonstrados

/-- Without an exceptional situation there is nothing to authorise, in education either. -/
example (e a b c d : Bool) :
    requisitosCumpridos e ⟨false, a, b, c, d⟩ = false := by
  simp [requisitosCumpridos]

/-- Source: Lei 82-B/2014 [corpo] art. 65 n.os 1 to 3 (vigor 1900-01-01). Whether `recrutados`
workers may be recruited. `autorizacao` is the maximum number set by the members of the Government
for finance and local administration, if they authorised. The staff hirings of a municipal
adjustment plan (n.º 3) follow it too. -/
def recrutamentoPermitido (vedado educacao : Bool) (autorizacao : Option Nat)
    (r : RequisitosAutorizacao) (recrutados : Nat) : Bool :=
  !vedado || (requisitosCumpridos educacao r &&
    (match autorizacao with
    | some maximo => decide (recrutados ≤ maximo)
    | none => false))

/-- Source: Lei 82-B/2014 [corpo] art. 65 n.os 5 and 6 (vigor 1900-01-01). Hirings and
appointments in breach are null, with the effects of art. 47 n.os 5 to 7, except for the needs in
education of n.º 6. -/
def contratacaoNula (vedado educacao : Bool) (autorizacao : Option Nat) (r : RequisitosAutorizacao)
    (recrutados : Nat) : Bool :=
  !recrutamentoPermitido vedado educacao autorizacao r recrutados && !educacao

/-- In education a hiring without authorisation is still in breach, but it is not null by this
article. -/
theorem educacao_sem_autorizacao_nao_e_nula (r : RequisitosAutorizacao) (n : Nat) :
    recrutamentoPermitido true true none r n = false ∧
      contratacaoNula true true none r n = false := by
  simp [recrutamentoPermitido, contratacaoNula]

/-- Outside education, and where n.º 1 bars the procedure, a hiring escapes nullity only with every
requirement and an authorisation whose maximum covers it. -/
theorem nao_nula_iff_autorizada (a : Option Nat) (r : RequisitosAutorizacao) (n : Nat) :
    contratacaoNula true false a r n = false ↔
      requisitosCumpridos false r = true ∧ ∃ maximo, a = some maximo ∧ n ≤ maximo := by
  cases a <;> simp [recrutamentoPermitido, contratacaoNula]

end Law.Acts.Lei_82_B_2014.P002
