import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# DL n.º 157/2006 (works in leased buildings: denúncia, suspension, obras coercivas, works by the tenant), batch 007

Unqualified article numbers are those of DL 157/2006 (ctx `corpo`).

## Formalized
* art. 1 (scope; the special regime for pre-RAU housing contracts with a tenant aged 65+ or disabled ≥ 60 %),
  3 (vacating for conservation works), 4 (what is a "remodelação ou restauro profundos"; 10-day access deadline),
  6 (denúncia for remodelação: indemnity floor, rehousing, 60-day agreement window, fall-backs, historic shops),
  7-A (demolition where a shop of historic interest is installed; doubled and ten-year indemnities),
  8 (form and timing of the denúncia, confirmation, vacating date, split payment of the indemnity),
  9-A (tenant's right of first refusal on a new lease), 10-A (suspension; tenant's alternative denúncia;
  reoccupation), 13 (occupation after coercive works), 16 (notice of administrative eviction), 17 (reoccupation),
  18 (recovery of the cost of coercive works out of the rents; 50 % withdrawal), 19 (deposit of rents),
  22-C (notices of works by the tenant), 22-D (tenant's compensation), 25 (denúncia against a tenant aged 65+ or
  disabled), 26-A (suspension against such a tenant), 45 (contraordenação of the technician).

## Modelling choices and readings
* Months and years are counted with `addMonths`/`addYears` of `Law.Civil.GeralObrigacoes` (CC art. 279 c));
  days with `Date.addDays`. A minimum notice of N days is `start + N ≤ event`; in
  months or years it is counted back (last item). "No prazo de N" is `act ≤ start + N`.
* Facts left to judgment (indispensability, "condições análogas", "adequado", "justo impedimento", viability of
  safeguarding a shop, the conservation level of Portaria 1192-B/2006) are `Bool` inputs. Rents, VPT, the INE median
  price, RABC and RMNA are `Cents` inputs. Areas are whole m².
* Art. 3 n.º 5: "nos oito anos anteriores" is read as: the last use was at least 8 years (CC art. 279) before the new
  communication. Art. 3 n.º 4: the "prazo máximo da desocupação" is the 60 days of n.º 1.
* Art. 6 n.º 1 a): "dois anos de renda" is 24 monthly rents; the floor "duas vezes o montante de 1/15 do VPT" is kept
  exact by working in fifteenths of a cent. The quadro of n.º 5 (types of dwelling per household) is "ver documento
  original" in the DB, so adequacy of a dwelling is a `Bool` input.
* Art. 6 n.º 9 gives the indemnity as fall-back only when the tenant refuses a conforming rehousing offer or, for a
  non-housing lease, rehousing is impossible. For a housing lease where rehousing is impossible and there is no
  agreement, n.º 2 keeps the landlord bound to rehouse (`contrapartida`): no fall-back is written.
* Art. 7-A n.º 3: the doubling is applied to the floor of art. 6 n.º 1 a). Art. 7-A n.º 4 ("dez anos de renda") is
  read as prevailing over n.º 3 where both apply (culpable breach of the duty of conservation); the cases overlap
  (`art7A_n3_n4_sobrepoem`).
* Art. 8 n.º 4: "o termo do último prazo" compares the 60 days after receipt of the confirmation with the end of the
  n.º 1 period. Two readings of the end of that period: the legal minimum (communication + 6 months, the one used in
  `prazoDesocupacao`) or the date stated in the notice; they differ (`art8_n4_leituras_diferem`).
  At a month end the first one can fall before the first date that n.º 1 admits: for a communication
  of 31 August it gives 28 February, and n.º 1 admits 1 March.
* Art. 8 n.º 5: "metade ... após a confirmação" is read as at least half paid by confirmation, the whole by delivery.
* Art. 22-D n.º 1: "despesas das obras ... e respetivos juros, acrescidas de 5 %": "acrescidas" agrees with
  "despesas", so the 5 % is applied to the works only (`compensacao100`); applying it to the interest too gives a
  different amount exactly when interest is non-zero (`art22D_leituras_diferem_iff`).
* Art. 45 n.º 4 (tentativa "especialmente atenuada") is not computed here (RGCO special attenuation not read).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* Art. 22-D n.º 3 says "compensação devida nos termos do n.º 2"; the compensation is defined in n.º 1, but n.º 2
  itself speaks of "compensação devida nos termos do presente artigo", so the rule is unchanged.
* Art. 7-A n.º 1 b) forbids authorising the demolition whenever the ruin was caused by breach of the duty of
  conservation, yet n.º 3 and n.º 4 price exactly that situation (`art7A_n1_bloqueia_ruina_por_incumprimento`). They
  still operate when demolition is not "permitted" under n.º 1 but ordered (art. 7 n.º 1 a)), so this is left as a note.
* Art. 6 n.º 1 a) floor: the VPT floor binds exactly when the monthly rent is at most VPT/180
  (`art6_piso_vpt_vincula_iff`).

## Findings
* Art. 45 n.º 1 punishes «falsas declarações dos técnicos autores de projetos no termo de
  responsabilidade previsto na alínea a) do n.º 2 do artigo 8.º»; in the text in force art. 8 n.º 2
  a) is «De comprovativo de que foi iniciado [...] procedimento de controlo prévio» and the
  technician's «termo de responsabilidade» is alínea b). The cross-reference names an alínea that
  holds no termo. Read literally, the offence matches no termo (`art45_remissao_literal_sem_termo`);
  this is the rejected reading, since the conduct is described in the text.
* Art. 7-A n.º 4 and art. 25 n.º 3 measure the rent by «alíneas a) e b) do n.º 2 do artigo 35.º» of
  the NRAU, and art. 25 n.º 4 cites «o disposto no n.º 7, na alínea a) do n.º 9 e no n.º 10 do
  artigo 36.º do NRAU». In the NRAU text in force (vigor 2023-10-07) art. 35 n.º 2 is «A renda pode
  ser atualizada nos termos do artigo 24.º» (no alíneas) and art. 36 n.os 7 and 9 are «(Revogado.)»:
  the targets of the references do not exist in that text. The effect depends on the kind of
  reference (`art25_art7A_remissoes_sem_objeto`). Read as dynamic references, the ten-year indemnity
  and the new rent have no measure; read as static (the NRAU text when the references were written),
  the measure is kept.

## Left out
Art. 1 n.º 1 lists the subject matters only; art. 4 n.º 4, 6 n.º 6 and 8, 7-A n.º 2 and 45 n.ºs 6–8 assign
competences with nothing to decide.
-/

namespace Law.Acts.DL_157_2006.P007

open Law
open Law.Prazos (mesesAntes)
open Law.Civil.GeralObrigacoes (addMonths addYears dmax)

/-! ## Art. 1 — scope -/

/-- Personal condition of the tenant (age in whole years, degree of disability in %). -/
structure Arrendatario where
  idadeAnos : Nat
  grauIncapacidade : Nat
  deriving Repr

/-- Source: DL 157/2006 [corpo] art. 1 n.º 2 a) (vigor 2019-02-13). Tenant aged 65 or more, or with a proven degree of
disability of 60 % or more. -/
def condicaoProtegida (a : Arrendatario) : Bool :=
  decide (65 ≤ a.idadeAnos) || decide (60 ≤ a.grauIncapacidade)

/-- The two matters of art. 1 n.º 2. -/
inductive MateriaN2 | denunciaOuSuspensao | obrasPeloArrendatario
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 1 n.º 2 (vigor 2019-02-13). The special regime for housing contracts concluded
before the RAU applies: under a) (denúncia or suspension for demolition or deep works) only if the tenant meets the
age/disability condition; under b) (works by the tenant) to every such contract. -/
def regimeEspecialPreRAU (habitacional celebradoAntesDoRAU : Bool) (a : Arrendatario) : MateriaN2 → Bool
  | .denunciaOuSuspensao => habitacional && celebradoAntesDoRAU && condicaoProtegida a
  | .obrasPeloArrendatario => habitacional && celebradoAntesDoRAU

/-! ## Art. 3 — vacating for conservation works -/

structure PedidoDesocupacao where
  /-- vacating indispensable for the works of art. 2 n.º 1 -/
  indispensavel : Bool
  /-- date of the landlord's communication (n.º 3) -/
  comunicacao : Date
  /-- date set for vacating -/
  dataDesocupacao : Date
  /-- period needed for the works, in days -/
  diasNecessarios : Nat
  /-- the communication states the period, the rehousing conditions and the dates for keys and vacating (n.º 3) -/
  conteudoCompleto : Bool
  /-- rehousing in analogous conditions (n.º 2, art. 6 n.ºs 3 to 5) -/
  realojamentoAnalogo : Bool
  /-- communication of the last earlier use of the same faculty, if any -/
  usoAnterior : Option Date
  /-- start of effective duration of the contract -/
  inicioContrato : Date

/-- Source: DL 157/2006 [corpo] art. 3 n.º 1 a 3 e 5 (vigor 2015-01-18); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The landlord may require the tenant to vacate: vacating
indispensable, at least three months' notice, period at most 60 days, complete communication,
analogous rehousing, faculty unused for eight years, contract with at least two years of effective
duration. -/
def pedidoValido (p : PedidoDesocupacao) : Bool :=
  p.indispensavel && decide (p.comunicacao ≤ mesesAntes p.dataDesocupacao 3) &&
  decide (p.diasNecessarios ≤ 60) &&
  p.conteudoCompleto && p.realojamentoAnalogo &&
  (match p.usoAnterior with
   | none => true
   | some u => decide (addYears u 8 ≤ p.comunicacao)) &&
  decide (addYears p.inicioContrato 2 ≤ p.comunicacao)

/-- Notice on 30 November to vacate on 28 February: the last day was 28 November. -/
example : pedidoValido
    ⟨true, ⟨2025, 11, 30⟩, ⟨2026, 2, 28⟩, 30, true, true, none, ⟨2020, 1, 1⟩⟩ = false := by decide

/-- Source: DL 157/2006 [corpo] art. 3 n.º 4 (vigor 2015-01-18). The tenant is entitled to damages when the vacating
lasts longer than the 60-day maximum. -/
def direitoIndemnizacaoArt3 (diasEfetivos : Nat) : Bool := decide (60 < diasEfetivos)

/-! ## Art. 4 — deep remodelling or restoration -/

inductive TipoObra | reconstrucao | alteracao | ampliacao | outra
  deriving DecidableEq, Repr

structure Obra where
  tipo : TipoObra
  /-- resulting conservation level "bom ou superior" (Portaria 1192-B/2006 art. 6 n.º 3 table) -/
  nivelBomOuSuperior : Bool
  /-- cost of the works on the leased unit, VAT included -/
  custoComIVA : Cents
  /-- INE median sale price per m² for the concelho, previous quarter -/
  medianaPorM2 : Cents
  /-- gross construction area of the leased unit, m² -/
  areaBrutaM2 : Nat

/-- Source: DL 157/2006 [corpo] art. 4 n.º 1 (vigor 2019-02-13). Reconstruction, or alteration/extension resulting in a
conservation level of "bom" or better and costing (VAT included) at least 25 % of median price × gross area. -/
def remodelacaoProfunda (o : Obra) : Bool :=
  match o.tipo with
  | .reconstrucao => true
  | .alteracao | .ampliacao =>
      o.nivelBomOuSuperior && decide (25 * o.medianaPorM2 * (o.areaBrutaM2 : Int) ≤ 100 * o.custoComIVA)
  | .outra => false

/-- Source: DL 157/2006 [corpo] art. 4 n.º 5 (vigor 2019-02-13). Extra elements of the prior-control application:
the lease situation, and for alteration/extension the total budget and the caderneta predial. -/
def requerimentoCompleto (o : Obra) (indicaArrendamento orcamento caderneta : Bool) : Bool :=
  indicaArrendamento &&
  (match o.tipo with
   | .alteracao | .ampliacao => orcamento && caderneta
   | _ => true)

/-- Source: DL 157/2006 [corpo] art. 4 n.º 6 (vigor 2019-02-13). The competent bodies must ensure the tenant's access
to the file within the non-extendable period of 10 days. -/
def acessoTempestivo (pedido acesso : Date) : Bool := decide (acesso ≤ pedido.addDays 10)

theorem art4_monotona_no_custo (o : Obra) (c : Cents) (h : o.custoComIVA ≤ c)
    (hr : remodelacaoProfunda o = true) : remodelacaoProfunda { o with custoComIVA := c } = true := by
  obtain ⟨t, n, k, m, a⟩ := o
  simp only at h
  generalize hX : 25 * m * (a : Int) = X
  cases t <;> simp only [remodelacaoProfunda, hX, Bool.and_eq_true, decide_eq_true_eq] at hr ⊢
  · exact ⟨hr.1, by unfold Cents at *; omega⟩
  · exact ⟨hr.1, by unfold Cents at *; omega⟩
  · exact hr

/-! ## Art. 6 — denúncia for deep works -/

/-- Source: DL 157/2006 [corpo] art. 6 n.º 1 a) (vigor 2019-02-13). Minimum indemnity, in fifteenths of a cent:
two years of rent (24 monthly rents), never below twice 1/15 of the VPT. -/
def indemnizacaoMinima15 (rendaMensal vpt : Cents) : Int := max (15 * 24 * rendaMensal) (2 * vpt)

/-- An indemnity `x` (cents) satisfies the floor of art. 6 n.º 1 a). -/
def indemnizacaoSuficiente (x rendaMensal vpt : Cents) : Bool :=
  decide (indemnizacaoMinima15 rendaMensal vpt ≤ 15 * x)

/-- The VPT floor binds exactly when the monthly rent is at most VPT/180. -/
theorem art6_piso_vpt_vincula_iff (r v : Cents) :
    indemnizacaoMinima15 r v = 2 * v ↔ 180 * r ≤ v := by
  unfold indemnizacaoMinima15; unfold Cents at *; omega

structure Realojamento where
  meses : Nat
  mesmaFreguesiaOuLimitrofe : Bool
  estadoIgualOuSuperior : Bool
  /-- type within the quadro of n.º 5 (not in the DB text) -/
  adequadoAoAgregado : Bool
  rendaEEncargosAnalogos : Bool

/-- Source: DL 157/2006 [corpo] art. 6 n.º 1 b), n.ºs 3 a 5 (vigor 2019-02-13). Conforming rehousing: at least three
years, same or neighbouring freguesia, equal or better state, adequate to the household, analogous rent and charges. -/
def realojamentoConforme (r : Realojamento) : Bool :=
  decide (36 ≤ r.meses) && r.mesmaFreguesiaOuLimitrofe && r.estadoIgualOuSuperior && r.adequadoAoAgregado &&
  r.rendaEEncargosAnalogos

inductive Contrapartida | indemnizacao | realojamento
  deriving DecidableEq, Repr

structure Negociacao where
  /-- receipt of the landlord's communication (CC art. 1103 n.º 1) -/
  rececao : Date
  /-- agreement reached, with its date -/
  acordo : Option (Date × Contrapartida)
  habitacional : Bool
  realojamentoPossivel : Bool
  /-- the tenant refused a rehousing offer conforming to n.ºs 3 to 5 -/
  recusouPropostaConforme : Bool
  /-- shop or entity of local historic, cultural or social interest in the unit (n.º 7) -/
  interesseHistorico : Bool

/-- Source: DL 157/2006 [corpo] art. 6 n.ºs 1, 2, 7 e 9 (vigor 2019-02-13). What the landlord owes: `none` when the
regime does not apply (historic shop, n.º 7); the agreed alternative if agreed within 60 days of receipt; otherwise
rehousing (n.º 2), replaced by the indemnity when the tenant refuses a conforming offer or, for a non-housing lease,
rehousing is impossible (n.º 9). -/
def contrapartida (n : Negociacao) : Option Contrapartida :=
  if n.interesseHistorico then none
  else match n.acordo with
    | some (d, c) => if d ≤ n.rececao.addDays 60 then some c
        else if n.recusouPropostaConforme || (!n.habitacional && !n.realojamentoPossivel) then some .indemnizacao
        else some .realojamento
    | none =>
        if n.recusouPropostaConforme || (!n.habitacional && !n.realojamentoPossivel) then some .indemnizacao
        else some .realojamento

/-- A housing lease with impossible rehousing, no agreement and no refusal still leaves the landlord bound to
rehouse: n.º 9 gives the indemnity fall-back only to non-housing leases. -/
theorem art6_habitacional_sem_realojamento_possivel (d : Date) :
    contrapartida ⟨d, none, true, false, false, false⟩ = some .realojamento := by
  simp [contrapartida]

/-- Outside n.º 7 the article always yields one of the two alternatives. -/
theorem art6_sempre_determinada (n : Negociacao) (h : n.interesseHistorico = false) :
    (contrapartida n).isSome = true := by
  unfold contrapartida
  rw [if_neg (by simp [h])]
  split
  · split
    · rfl
    · split <;> rfl
  · split <;> rfl

/-! ## Art. 7-A — demolition where a historic shop is installed -/

structure Demolicao where
  ruina : Bool
  primaziaBemSuperior : Bool
  /-- safeguarding or moving the shop is viable and reasonable -/
  salvaguardaViavel : Bool
  /-- the ruin was caused by breach of the owner's duty of conservation (RJUE art. 89 / RJRU art. 6) -/
  ruinaPorIncumprimentoConservacao : Bool
  /-- the ruin results from culpable act or omission of the owner -/
  ruinaCulposa : Bool

/-- Source: DL 157/2006 [corpo] art. 7-A n.º 1 (vigor 1900-01-01). The municipality may permit the demolition only
in ruin or proven primacy of a higher legal good, safeguarding not viable, and the ruin not caused by breach of the duty
of conservation. -/
def demolicaoPermitida (d : Demolicao) : Bool :=
  (d.ruina || d.primaziaBemSuperior) && !d.salvaguardaViavel && !(d.ruina && d.ruinaPorIncumprimentoConservacao)

/-- Source: DL 157/2006 [corpo] art. 7-A n.ºs 3 e 4 (vigor 1900-01-01). Indemnity owed on demolition, in fifteenths
of a cent: ten years of rent at the art. 35 NRAU measure (`rendaArt35`, an input) for a culpable ruin (n.º 4); twice
the art. 6 n.º 1 a) floor for a ruin caused by breach of the duty of conservation (n.º 3); the art. 6 floor otherwise
(art. 7 n.º 2). -/
def indemnizacaoDemolicao15 (d : Demolicao) (rendaMensal vpt rendaArt35Mensal : Cents) : Int :=
  if d.ruina && d.ruinaCulposa then 15 * 120 * rendaArt35Mensal
  else if d.ruina && d.ruinaPorIncumprimentoConservacao then 2 * indemnizacaoMinima15 rendaMensal vpt
  else indemnizacaoMinima15 rendaMensal vpt

/-- Breach of the duty of conservation that causes the ruin always blocks the permission of n.º 1. -/
theorem art7A_n1_bloqueia_ruina_por_incumprimento (d : Demolicao) (h1 : d.ruina = true)
    (h2 : d.ruinaPorIncumprimentoConservacao = true) : demolicaoPermitida d = false := by
  simp [demolicaoPermitida, h1, h2]

/-- n.ºs 3 and 4 overlap (culpable breach of the duty of conservation); the amounts differ. -/
theorem art7A_n3_n4_sobrepoem :
    let d : Demolicao := ⟨true, false, false, true, true⟩
    indemnizacaoDemolicao15 d 100000 0 0 ≠ 2 * indemnizacaoMinima15 100000 0 := by
  decide

/-! ## Art. 8 — effecting the denúncia -/

structure ComunicacaoDenuncia where
  comunicacao : Date
  dataPretendida : Date
  fundamentoExpresso : Bool
  /-- n.º 2 a) proof that prior control was started -/
  comprovativoControloPrevio : Bool
  /-- n.º 2 b) technician's termo de responsabilidade -/
  termoResponsabilidade : Bool
  /-- works of alteration or extension (art. 4 n.º 1 b)) -/
  alteracaoOuAmpliacao : Bool
  /-- n.º 2 c) copy of the art. 4 n.º 5 b) elements and municipal certificate -/
  copiaEAtestado : Bool

/-- Source: DL 157/2006 [corpo] art. 8 n.ºs 1 e 2 (vigor 2019-02-13); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The denúncia is effective only with six months' notice, the
express ground, and the documents of n.º 2 (c) only for alteration or extension). -/
def denunciaEficaz (c : ComunicacaoDenuncia) : Bool :=
  decide (c.comunicacao ≤ mesesAntes c.dataPretendida 6) && c.fundamentoExpresso &&
  c.comprovativoControloPrevio &&
  c.termoResponsabilidade && (!c.alteracaoOuAmpliacao || c.copiaEAtestado)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : denunciaEficaz
    ⟨⟨2025, 8, 31⟩, ⟨2026, 2, 28⟩, true, true, true, false, false⟩ = false := by decide

inductive ControloPrevio | licenca | comunicacaoPrevia
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 8 n.º 3 (vigor 2019-02-13). The confirmation needs proof of the licence's grant,
or that the comunicação prévia was not rejected. -/
def confirmacaoEficaz : ControloPrevio → (deferido naoRejeitada : Bool) → Bool
  | .licenca, deferido, _ => deferido
  | .comunicacaoPrevia, _, naoRejeitada => naoRejeitada

/-- Source: DL 157/2006 [corpo] art. 8 n.º 4 (vigor 2019-02-13). Vacating date: 60 days after receipt of the
confirmation, or the end of the six-month period of n.º 1 if that ends later. -/
def prazoDesocupacao (comunicacao rececaoConfirmacao : Date) : Date :=
  dmax (rececaoConfirmacao.addDays 60) (addMonths comunicacao 6)

/-- The alternative reading: the n.º 1 period ends on the date stated in the notice. -/
def prazoDesocupacaoDataPretendida (dataPretendida rececaoConfirmacao : Date) : Date :=
  dmax (rececaoConfirmacao.addDays 60) dataPretendida

theorem art8_n4_apos_60_dias (c r : Date) : r.addDays 60 ≤ prazoDesocupacao c r := by
  unfold prazoDesocupacao dmax; split
  · assumption
  · exact Nat.le_refl _

theorem art8_n4_apos_6_meses (c r : Date) : addMonths c 6 ≤ prazoDesocupacao c r := by
  unfold prazoDesocupacao dmax; split
  · exact Nat.le_refl _
  · rename_i h
    show (addMonths c 6).key ≤ (r.addDays 60).key
    have h' : ¬ (r.addDays 60).key ≤ (addMonths c 6).key := h
    omega

/-- Notice on 2025-01-10 for 2026-01-10, confirmation received 2025-08-01: the readings give different dates. -/
theorem art8_n4_leituras_diferem :
    prazoDesocupacao ⟨2025, 1, 10⟩ ⟨2025, 8, 1⟩ ≠ prazoDesocupacaoDataPretendida ⟨2026, 1, 10⟩ ⟨2025, 8, 1⟩ := by
  decide

/-- Source: DL 157/2006 [corpo] art. 8 n.º 5 (vigor 2019-02-13). At least half of the indemnity is paid after the
confirmation, the rest on delivery of the premises, failing which the denúncia is ineffective. -/
def pagamentoEficaz (total pagoNaConfirmacao pagoNaEntrega : Cents) : Bool :=
  decide (total ≤ 2 * pagoNaConfirmacao) && decide (total ≤ pagoNaConfirmacao + pagoNaEntrega)

/-! ## Art. 9-A — right of first refusal -/

/-- Source: DL 157/2006 [corpo] art. 9-A n.ºs 1 a 3 (vigor 1900-01-01). The former tenant's preference binds the
landlord for a new lease made within two years of the end of the contract, and is exercised within 15 days. -/
def preferenciaExercida (cessacao novoArrendamento comunicacaoProjeto resposta : Date) : Bool :=
  decide (novoArrendamento ≤ addYears cessacao 2) && decide (resposta ≤ comunicacaoProjeto.addDays 15)

/-! ## Art. 10-A and art. 17 — suspension, tenant's denúncia, reoccupation -/

/-- Source: DL 157/2006 [corpo] art. 10-A n.º 1 (vigor 2019-02-13). The communication of suspension states the works
forcing vacating, the place and conditions of rehousing, and the start and expected duration. -/
def comunicacaoSuspensaoCompleta (obrasObrigamDesocupacao localECondicoes inicioEDuracao : Bool) : Bool :=
  obrasObrigamDesocupacao && localECondicoes && inicioEDuracao

/-- Source: DL 157/2006 [corpo] art. 10-A n.ºs 2 a 4 (vigor 2019-02-13). The tenant may terminate instead: notice
within 30 days of the communication, taking effect before the works start. -/
def denunciaArrendatarioValida (comunicacao denuncia efeitos inicioObras : Date) : Bool :=
  decide (denuncia ≤ comunicacao.addDays 30) && decide (efeitos < inicioObras)

/-- Source: DL 157/2006 [corpo] art. 10-A n.º 6 (vigor 2019-02-13). The contract lapses if the tenant does not reoccupy
within three months of the notice of completion, save justo impedimento. -/
def caducaPorNaoReocupacao (comunicacaoConclusao : Date) (reocupacao : Option Date) (justoImpedimento : Bool) :
    Bool :=
  !justoImpedimento &&
  (match reocupacao with
   | none => true
   | some r => decide (addMonths comunicacaoConclusao 3 < r))

/-- Source: DL 157/2006 [corpo] art. 17 (vigor 2012-11-12). Same lapse rule after coercive works: three months from the
promoter's notice of completion, save justo impedimento. -/
def caducaAposObrasCoercivas (comunicacaoFim : Date) (reocupacao : Option Date) (justoImpedimento : Bool) : Bool :=
  caducaPorNaoReocupacao comunicacaoFim reocupacao justoImpedimento

/-! ## Art. 13, 16, 18, 19 — coercive works -/

/-- Source: DL 157/2006 [corpo] art. 13 (vigor 2012-11-12). The promoter may occupy the building up to one year after
completion of the works; the occupation then ceases automatically. -/
def ocupacaoPermitida (conclusao d : Date) : Bool := decide (d ≤ addYears conclusao 1)

inductive MeioNotificacao | cartaRegistada | edital (portaDaCasa sedeJunta : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 16 (vigor 1900-01-01). Notice at least 30 days before the eviction, by registered
letter or by edital on the door and at the junta de freguesia, with the five items a) to e). -/
def notificacaoDespejoValida (notificacao despejo : Date) (meio : MeioNotificacao) (conteudoAaE : Bool) : Bool :=
  decide (notificacao.addDays 30 ≤ despejo) && conteudoAaE &&
  (match meio with
   | .cartaRegistada => true
   | .edital porta junta => porta && junta)

/-- Source: DL 157/2006 [corpo] art. 18 n.ºs 2 e 3 (vigor 2012-11-12). On the landlord's request proving that the rents
are indispensable, the promoter may authorise withdrawal of 50 % of the deposits; the decision is due within 10 days. -/
def levantamentoPermitido (rendasIndispensaveis autorizado : Bool) (depositos levantado : Cents) : Bool :=
  rendasIndispensaveis && autorizado && decide (2 * levantado ≤ depositos)

/-- Source: DL 157/2006 [corpo] art. 18 n.º 3 (vigor 2012-11-12). Authorisation issued within 10 days of the request. -/
def autorizacaoTempestiva (requerimento decisao : Date) : Bool := decide (decisao ≤ requerimento.addDays 10)

/-- Source: DL 157/2006 [corpo] art. 19 (vigor 2012-11-12). The tenant deposits the rent while the promoter is not fully
reimbursed; the promoter notifies the end of the duty within 10 days of full reimbursement. -/
def deveDepositar (custoAResarcir recebido : Cents) : Bool := decide (recebido < custoAResarcir)

/-- Source: DL 157/2006 [corpo] art. 19 n.º 2 (vigor 2012-11-12). Notification of the end of the duty to deposit within
10 days of full reimbursement. -/
def notificacaoCessacaoTempestiva (ressarcimento notificacao : Date) : Bool :=
  decide (notificacao ≤ ressarcimento.addDays 10)

/-! ## Art. 22-C and 22-D — works by the tenant -/

/-- Source: DL 157/2006 [corpo] art. 22-C n.ºs 1 e 3 (vigor 1900-01-01). Notice of intent at least 15 days before the
works start (with facts, budget, quantities, dates, rehousing needs); notice of completion within 30 days, with
receipts and the amounts of art. 22-D. -/
def comunicacoesObrasArrendatario (comunicacao inicio conclusao comunicacaoConclusao : Date)
    (conteudoN1 conteudoN3 : Bool) : Bool :=
  decide (comunicacao.addDays 15 ≤ inicio) && conteudoN1 &&
  decide (comunicacaoConclusao ≤ conclusao.addDays 30) && conteudoN3

/-- Source: DL 157/2006 [corpo] art. 22-D n.º 1 (vigor 1900-01-01). Compensation, in hundredths of a cent: works
expenses plus 5 %, their interest, and the cost of temporary rehousing. -/
def compensacao100 (despesas juros realojamento : Cents) : Int := 105 * despesas + 100 * juros + 100 * realojamento

/-- Alternative reading: 5 % also on the interest. -/
def compensacao100JurosAcrescidos (despesas juros realojamento : Cents) : Int :=
  105 * (despesas + juros) + 100 * realojamento

theorem art22D_leituras_diferem_iff (d j r : Cents) :
    compensacao100 d j r ≠ compensacao100JurosAcrescidos d j r ↔ j ≠ 0 := by
  unfold compensacao100 compensacao100JurosAcrescidos; unfold Cents at *; omega

/-- Source: DL 157/2006 [corpo] art. 22-D n.ºs 2, 3 e 5 (vigor 1900-01-01). Compensation still owed after the works
(hundredths of a cent): compensation minus what was deducted from the rents; owed also if the lease ends earlier. -/
def compensacaoEmDivida100 (despesas juros realojamento deduzido : Cents) : Int :=
  compensacao100 despesas juros realojamento - 100 * deduzido

/-- Source: DL 157/2006 [corpo] art. 22-D n.º 4 (vigor 1900-01-01). Direct payment by the landlord in a period of not
less than 60 days, or deduction from future rents. -/
inductive ModalidadePagamento | pagamentoDireto (prazoDias : Nat) | deducaoRendas
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 22-D n.º 4 a) (vigor 1900-01-01). Direct payment term of at least 60 days. -/
def modalidadeValida : ModalidadePagamento → Bool
  | .pagamentoDireto p => decide (60 ≤ p)
  | .deducaoRendas => true

/-! ## Art. 25 and 26-A — tenants aged 65+ or disabled -/

inductive RegimeRenda | art35n2ab | art36n7n9an10
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 25 n.ºs 1 a 4 (vigor 2019-02-13). For a protected tenant, rehousing under art. 6
n.º 1 b) is a new contract of indefinite duration; its rent follows the art. 35 n.º 2 a) b) NRAU criteria, or the
art. 36 criteria when the household RABC is below five RMNA. `none` when the tenant is not protected. -/
def regimeRendaNovoContrato (a : Arrendatario) (rabc rmna : Cents) : Option RegimeRenda :=
  if condicaoProtegida a then
    some (if rabc < 5 * rmna then .art36n7n9an10 else .art35n2ab)
  else none

/-- Source: Lei 6/2006 [decreto] art. 35 n.º 2 (vigor 2023-10-07). "A renda pode ser atualizada nos termos do artigo
24.º": the paragraph in force has no alíneas. -/
def alineasArt35n2 : List Char := []

/-- Source: Lei 6/2006 [decreto] art. 36 (vigor 2023-10-07). Numbers in force (7 to 9 and 11 to 13 revoked). -/
def numerosVigentesArt36 : List Nat := [1, 2, 3, 4, 5, 6, 10]

/-- Finding: the rent criteria cited by art. 7-A n.º 4 and art. 25 n.ºs 3 and 4 do not exist in the NRAU in force. -/
theorem art25_art7A_remissoes_sem_objeto :
    'a' ∉ alineasArt35n2 ∧ 'b' ∉ alineasArt35n2 ∧ 7 ∉ numerosVigentesArt36 ∧ 9 ∉ numerosVigentesArt36 := by
  decide

/-- Source: DL 157/2006 [corpo] art. 26-A n.ºs 1 a 3 (vigor 2019-02-13). A protected tenant who terminates under
art. 10-A n.º 2 is owed the art. 6 n.º 1 a) indemnity (art. 10-A gives none to others). -/
def indemnizacaoNaDenunciaDoArrendatario (a : Arrendatario) : Bool := condicaoProtegida a

/-- The cliff: at 64 years (and below 60 % disability) the tenant who terminates gets nothing; at 65, the indemnity. -/
theorem art26A_degrau :
    indemnizacaoNaDenunciaDoArrendatario ⟨64, 59⟩ = false ∧ indemnizacaoNaDenunciaDoArrendatario ⟨65, 0⟩ = true := by
  decide

/-! ## Art. 45 — contraordenação -/

/-- Source: DL 157/2006 [corpo] art. 45 n.ºs 2 e 3 (vigor 2012-11-12). Coima frame (cents): 3 000 € to 200 000 €;
negligence halves both limits. -/
def coimaArt45 (negligente : Bool) : Cents × Cents :=
  if negligente then (150000, 10000000) else (300000, 20000000)

/-- Source: DL 157/2006 [corpo] art. 45 n.º 5 (vigor 2012-11-12). Accessory ban on the profession of at most four
years. -/
def interdicaoValida (anos : Nat) : Bool := decide (anos ≤ 4)

theorem art45_negligencia_metade :
    (coimaArt45 false).1 = 2 * (coimaArt45 true).1 ∧ (coimaArt45 false).2 = 2 * (coimaArt45 true).2 := by decide

/-- The documents of art. 8 n.º 2, as listed in the text in force. -/
inductive DocumentoArt8n2 | comprovativoControloPrevio | termoResponsabilidadeTecnico | copiaElementosEAtestado
  deriving DecidableEq, Repr

/-- Source: DL 157/2006 [corpo] art. 8 n.º 2 (vigor 2019-02-13). Alínea → document. -/
def documentoAlinea : Char → Option DocumentoArt8n2
  | 'a' => some .comprovativoControloPrevio
  | 'b' => some .termoResponsabilidadeTecnico
  | 'c' => some .copiaElementosEAtestado
  | _ => none

def eTermoDeResponsabilidade : DocumentoArt8n2 → Bool
  | .termoResponsabilidadeTecnico => true
  | _ => false

/-- Source: DL 157/2006 [corpo] art. 45 n.º 1 (vigor 2012-11-12). The offence: false statements by a project
technician in the termo de responsabilidade "previsto na alínea a) do n.º 2 do artigo 8.º" (literal reading). -/
def infracaoArt45Literal (declaracaoFalsa : Bool) : Bool :=
  declaracaoFalsa && ((documentoAlinea 'a').map eTermoDeResponsabilidade == some true)

/-- Read literally, the cited alínea a) is not a termo de responsabilidade (that is alínea b)), so
the offence never occurs: the rejected reading, which shows that the reference does not match. -/
theorem art45_remissao_literal_sem_termo :
    (documentoAlinea 'a').map eTermoDeResponsabilidade = some false ∧
    (documentoAlinea 'b').map eTermoDeResponsabilidade = some true ∧
    ∀ f, infracaoArt45Literal f = false := by
  refine ⟨rfl, rfl, ?_⟩
  intro f; cases f <;> rfl

end Law.Acts.DL_157_2006.P007
