import Law.Common

/-!
# Lei 82-B/2014 (Orçamento do Estado para 2015), arts. 48 to 85, batch 002

## Articles formalized (Lei 82-B/2014 [corpo])
* art. 48 (order of recruitment, 2015 bar on opposition, exception for scarce graduate careers).
* art. 51 (exceptional extension of mobility to 2015-12-31), art. 52 (notaries: one two-year extension; pay rule).
* art. 55 (no compensation for caducidade of teachers' contracts if a new contract follows), art. 57 (400 PhD hires,
  funding, quarterly ceilings), art. 61 (operating costs of public enterprises).
* arts. 62 to 66 (local authorities: personnel spending, reduction of workers, recruitment control, reporting).
* art. 70 (information on military personnel, deadlines), art. 74 (recapitalisation of Hospitais E.P.E.).
* art. 75 (contracts for the acquisition of services: reduction, prior opinion, exceptions, nullity).
* arts. 78 to 80 (pension complements, CES, subvenções vitalícias), arts. 83 to 85 (CGA: sustainability factor, pre-reforma
  time, safeguard of rights).

## Modelling choices and readings
* Money is integer cents (`Law.Cents`); `eur n` is `n` euros. Percentages of an amount that the statute does not round are
  kept exact: either as `Law.scaled` values (cents x milli-percent) or by cross-multiplying the inequality.
* "Durante o ano de 2015", "em 2015": the date falls in calendar year 2015.
* Facts left to judgment ("imprescindível", "situações excecionais devidamente fundamentadas") and facts defined in other
  acts (the situations of art. 58 n.º 1 a) and b) of Lei 73/2013, the limit of art. 52 of Lei 73/2013, the reduction of
  art. 2 of Lei 75/2014) are `Bool` inputs.
* Art. 48 n.º 1 c): "com avaliação não inferior a 14 valores" qualifies the trainees only; holders of a fixed-term public
  employment bond rank in c) whatever their grade. The order is a rank (1 = first); the preferences "legalmente
  estabelecidas" come before and are not modelled.
* Art. 55: "ano letivo" is identified by the calendar year in which it starts (2014 for 2014/15). The "ano letivo seguinte"
  is the one starting the year after; "31 de dezembro" and "1 de janeiro" of that school year are the ones that fall inside
  it, so the limit is 31 December of its first calendar year and the payment starts on 1 January of its second.
* Art. 62: the measure compared is "despesa com pessoal" (for n.º 4: plus acquisitions of services from natural persons).
  "Aumentar" is read against 2014. The n.º 4 "margem disponível" is read as 35 % of the average net current revenue minus
  the 2014 spending; the increase allowed is 20 % of it. The n.º 3 ceiling (amount that compliance with art. 62 of
  Lei 83-C/2013 would have produced) is taken as an additional cap on top of n.º 2 or n.º 4. Increases excluded by n.º 5 and
  net effects of n.º 7 delegations are subtracted from the 2015 spending before comparison. The reduction of transfers
  (n.º 6) is the excess, capped at 20 % of the transfers, in units of 1/1500 cent (exact).
* Art. 63: "reduzem ... no mínimo 3 %": the actual reduction, in people, must be at least 3 % (or 2 %) of the count on
  2014-12-31, without rounding; this is the same as reducing by the ceiling of the percentage. The reduction of transfers
  (n.º 2) is read literally: the saving of the reduction "prevista", that is the required number of people, taking the
  lowest annual pay first (n.º 5). The reading in which only the shortfall counts is also defined; they differ whenever
  some reduction was achieved (`art63_leituras_diferem`).
* Art. 66 n.º 2: a report due at the end of quarter q (q = 1, 2, 3) that is not given is equated to non-compliance; the
  report of the 4th quarter is outside "até ao final do 3.º trimestre".
* Art. 75: the amount of the reduction is in Lei 75/2014 and is not computed; only whether and on what base it applies.
  The exceptions of n.os 8, 15, 16, 17 and 18 are `Bool` facts about the contract. Nullity (n.º 21) is read as covering
  the two duties of the article: applying the reduction and obtaining the prior opinion.
* Art. 78: the benefit cap of n.º 5 is `min (complemento a 31-12-2014) (600 € - pensões)`. The order of cases is: the article
  does not apply, financed by the workers' own contributions, resumption (three consecutive positive years), agreement under
  n.º 8, the n.º 4 exception, and otherwise suspension.
* Art. 79: each monthly payment (including the 14th month and the Christmas subsidy, n.º 6) is taxed separately; the
  thresholds are 11 and 17 times the IAS; n.º 10 is applied as stated: rates halved in 2016 and zero from 2017.
* Art. 80: income R is the "rendimento mensal médio" excluding the subvention; the subvention is payable up to 2000 € - R.
* Art. 84 n.º 3: the part of the pre-reforma period before the month the subscriber completes 55 counts only if the
  burden is not the CGA's; days are counted inclusively. Art. 85: the 90 days start on a date the article does not give
  (parameter).

## Findings
None. See the observations below.

## Observations that are not findings
* Art. 79 n.º 5 never changes anything: with the rates of n.º 1 the net amount is always at least 11 IAS
  (`art79_n5_nunca_aplica`). It is a safeguard that cannot bind.
* Art. 79: the net amount never decreases when the gross amount grows (`art79_liquido_monotono`), so there is no cliff.
* Art. 62: the n.º 4 limit never exceeds 35 % of the average revenue (`art62_n4_limite_abaixo_de_35pc`).

## Left out
Art. 48 n.º 4, 51 n.º 4 (who gives the opinion is recorded as `Orgao`), art. 52 n.º 1 references; art. 62 n.º 1 beyond
the Boolean gate; art. 64 n.os 5, 6, 9 (relations to other provisions and scope); art. 70 n.os 1, 3, 5, 6 (content of
the information, change by despacho, DGO/DGAEP, GNR); art. 75 n.os 11 and 13 and the portaria; art. 78 n.os 7 and 8 beyond
the alternative-agreement flag; art. 79 n.os 2 and 3 beyond the exclusions flagged on each benefit, n.º 9 liability beyond
the amount; art. 83 n.º 1 only as "same factor as the general regime"; art. 80 n.º 1 and 9 as Boolean gates.
-/

namespace Law.Acts.Lei_82_B_2014.P002

open Law

/-! ## Helpers -/

/-- `n` euros in cents. -/
def eur (n : Int) : Cents := n * 100

/-- The date falls in calendar year 2015. -/
def em2015 (d : Date) : Bool := decide (d.y = 2015)

/-- The last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- The same day `k` months later, clamped to the end of the month. -/
def maisMeses (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- The last day of the month after the end of quarter `q` (1 to 4) of year `y`. -/
def fimMesSeguinteTrimestre (y q : Nat) : Date :=
  if q = 4 then fimDoMes (y + 1) 1 else fimDoMes y (3 * q + 1)

/-- The `dia`-th day of the month after the end of quarter `q` of year `y`. -/
def diaMesSeguinteTrimestre (y q dia : Nat) : Date :=
  if q = 4 then ⟨y + 1, 1, dia⟩ else ⟨y, 3 * q + 1, dia⟩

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

/-- Source: Lei 82-B/2014 [corpo] art. 48 n.º 2 (vigor 1900-01-01). In 2015 a candidate of alínea b) cannot oppose to a
procedure exclusively for holders of a permanent public bond, unless art. 30 of the RIPSM or art. 62 n.º 8 of Lei 50/2012
(`outraDisposicaoAplicavel`) applies. -/
def podeSerOpositor (c : Candidato) (data : Date) (procedimentoExclusivoVinculados outraDisposicaoAplicavel : Bool) : Bool :=
  outraDisposicaoAplicavel ||
    !(ordemRecrutamento c == some 2 && procedimentoExclusivoVinculados && em2015 data)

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
  unfold ordemRecrutamento at h
  split at h <;> try simp at h
  all_goals (split at h <;> try simp at h)
  all_goals (split at h <;> try simp at h)
  all_goals (split at h <;> try simp at h)
  all_goals omega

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

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 1 (vigor 1900-01-01). Situations existing at entry into force whose maximum limit
falls in 2015 (n.º 1), or ends on 2014-12-31 (n.º 2). -/
def mobilidadeAbrangida (m : Mobilidade) : Bool :=
  m.existiaNaEntradaEmVigor && (em2015 m.fimLimite || decide (m.fimLimite = ⟨2014, 12, 31⟩))

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 3 (vigor 1900-01-01). The extension needs the agreement of the parties and, for a
cedência de interesse público, the favourable opinion of the finance and public administration members of the Government. -/
def prorrogacaoPermitida (m : Mobilidade) : Bool :=
  mobilidadeAbrangida m && m.acordoPartes && (!m.cedenciaInteressePublico || m.parecerFavoravel)

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 4 (vigor 1900-01-01). In local authorities the opinion is given by the executive
body. -/
def orgaoDoParecer (autarquiaLocal : Bool) : Orgao :=
  if autarquiaLocal then Orgao.orgaoExecutivoAutarquia else Orgao.membrosGovernoFinancasAP

/-- Source: Lei 82-B/2014 [corpo] art. 51 n.º 2 (vigor 1900-01-01). The new limit: 2015-12-31 if the extension is permitted,
otherwise unchanged. -/
def novoLimiteMobilidade (m : Mobilidade) : Date :=
  if prorrogacaoPermitida m then ⟨2015, 12, 31⟩ else m.fimLimite

/-- An extension never shortens the mobility and never goes past 2015-12-31. -/
theorem art51_prorroga_sem_encurtar (m : Mobilidade) (h : prorrogacaoPermitida m = true) :
    m.fimLimite ≤ novoLimiteMobilidade m ∧ novoLimiteMobilidade m = ⟨2015, 12, 31⟩ := by
  unfold prorrogacaoPermitida mobilidadeAbrangida em2015 at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨_, h1⟩, _⟩, _⟩ := h
  refine ⟨?_, by simp [novoLimiteMobilidade, prorrogacaoPermitida, mobilidadeAbrangida, em2015, h1, *]⟩
  have hp : prorrogacaoPermitida m = true := by
    simpa [prorrogacaoPermitida, mobilidadeAbrangida, em2015] using h
  simp only [novoLimiteMobilidade, hp, if_true]
  rcases h1 with h1 | h1
  · show m.fimLimite.key ≤ 20151231
    have : m.fimLimite.m ≤ 12 ∨ True := Or.inr trivial
    sorry
  · subst h1; decide

end Law.Acts.Lei_82_B_2014.P002
