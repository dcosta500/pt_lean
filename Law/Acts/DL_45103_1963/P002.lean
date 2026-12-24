import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 45103 (1963), batch 002: Código da Contribuição Industrial, groups B and C (declarations,
fixing of taxable profit, complaints, commission), rate, liquidation, interest and limitation

## Formalized (all [anexo], i.e. the Código)
arts. 55, 58, 60, 61, 62 (declarations of groups B and C, cessation); 64, 66, 67, 69 (information and fixing of lucro
tributável); 70, 71, 72, 75, 76 (complaint, deadlines, district commission, its voting); 78, 79 (appeal and revision);
80, 82, 83 (rate and reductions); 84, 85, 87 (liquidation); 93 (interest); 94 (limitation).

## Modelling choices and readings
* Amounts are integer escudos (`Escudos`, as in batch 001); `25000$00` is `25000`. Percentages are milli-percent (`Rate`).
  Money times rate is left exact (unit: escudo times milli-percent, or centi-escudo times milli-percent where stated).
* Deadlines "no prazo de trinta dias" / "nos trinta dias imediatos": `addDays 30` from the event. Art. 58 states no starting
  day, so only an upper bound is tested; art. 62 and art. 71 c) say "imediatos", so the first day is the day after the event.
* "Um ano" (arts. 78, 79) is the same month and day one year later (`umAnoDepois`); for 29 February the comparison is by
  date key, so the last day is then 28 February.
* Art. 78 § único: the appeal is an act in court, so the end of the year passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296; the holidays are those of
  today's calendar). The other reading: the appeal may be filed during the judicial holidays, so
  they are not equated to Sundays.
* Art. 55: "Até 15 de Abril" has no stated start; any day from 1 January of the filing year is accepted. The filing year is the
  year after the activities (the text says "no ano anterior"). "No mês de Fevereiro" is any day of February.
* Art. 58 § 2 d) ends "mas sem prejuízo do disposto nas alíneas anteriores". Main reading: the partition of the
  inheritance is one more sufficient circumstance. The stricter reading (partition counts only when the a)-c) circumstance of the
  property situation also holds) is `art58_p2_cessacaoVerificadaEstrita`; `art58_leituras_diferem` gives the case where they
  differ. Art. 58 § 3: the condition "situadas em concelhos ou bairros diferentes" is read as qualifying only the
  "instalações comerciais ou industriais", not the filiais and other permanent representations.
* Art. 61 c): «renda, ou taxa de ocupação, ou da soma anual dos ordenados e salários» is a list of
  quantities, each with its own before/after pair; any one varying by strictly more than 20 %
  triggers the duty.
* Art. 64 § 1 and § 2: the fixed days (31 May, 10 February) fall in the year given as input.
* Art. 66 a)/b): "quando deva presumir" / "deva concluir" are the Bool inputs `presumeLucro`, `concluiPodiaTerObtido`.
  Art. 66 § 2 sets a ceiling per person that applies to group B without regular accounts and to group C only.
* Art. 67: "mais de 25% ou em mais de 25000$00" is a disjunction (either threshold exceeded); `art67_leituras_diferem` compares
  with the conjunctive reading used in art. 79 § 3.
* Art. 70: complaint outcomes are `Seguimento70`; a partially upheld complaint is revised and notified (§ 3) and goes to the
  commission only if the taxpayer refuses (§ 4).
* Art. 72/76: the commission has four members (president, Fazenda delegate, two trade delegates); `art76_aprovada` is majority
  with the president's casting vote on a tie. Delegates of the contribuintes vote only on their own activity (§ 1).
* Art. 75 § único: "graduado conforme as circunstâncias, mas nunca superior a 5%": any amount from zero to 5 % of the colecta
  is admitted (the text gives no minimum); it exists only when the complaint is wholly rejected.
* Art. 80: the 18 % applies to "a parte da matéria colectável que exceda a do ano anterior em mais de 5%". Main reading
  (`parteAgravada`): the part above 105 % of the previous year's matéria colectável. Alternative reading
  (`parteAgravadaAlt`): once the matéria colectável exceeds 105 % of last year's, the whole excess over last year's is taxed
  at 18 %. "aquela matéria colectável seja superior a 100000$00" is read as the current year's (the first mentioned).
  Colecta is exact in units of 10^-7 escudo (centi-escudos times milli-percent).
* Art. 82: the Leis 2073 and 2081 are not in the text, so only the half-rate, the 15 years and the starting point stated in the
  article are encoded; the start is the end of the art. 18 n.º 2 exemption when there was one, else the first exploitation year.
* Art. 85: 50 % is exact (`/ 2`, floor on odd escudos). "15 de Setembro seguinte" is the first 15 September after liquidation.
  Art. 84: the group A declaration deadline is not in this batch and is an input.
* Art. 93: interest is `colecta * 12 % * dias / diasDoAno`; the text gives no year basis, so only the numerator
  `colecta * 12000 * dias` (to be divided by `diasDoAno * 100000`) is computed.
* Art. 94: "nos cinco anos seguintes àquele a que o lucro tributável respeite" is read on the year of the profit; the
  provisional liquidation of art. 85 b) (year Y, based on the profit of Y-1) then falls inside the window.

## What the theorems show
* The deadlines of group B (art. 55, 64, 69, 71, 75, 85 §) and of group C (arts. 60, 64, 69, 71, 75, 87) are ordered
  consistently (`cadeia_grupoB`, `cadeia_grupoC`).
* Art. 76: when the president and the Fazenda delegate agree, their position always prevails, whatever the trade delegates do
  (`art76_presidente_e_fazenda`); with the trade delegates absent, the president alone decides disagreements.
* Art. 80: a cliff at 100000$00 (`art80_degrau`) and two readings of "parte que exceda" (`art80_leituras_diferem`).
* Art. 60: a cliff of a full year depending on 30 September versus 1 October (`art60_degrau_ultimo_trimestre`).
* Arts. 85/87/94: the liquidations fall inside the five-year window.

## Findings
None. The points above (readings of art. 58 § 2 d), art. 67 and art. 80, the 29 February in art. 69 for group C) are
ambiguities or design choices rather than inconsistencies.

## Left out
Art. 55 § 2 (organisation of forms by the Direcção-Geral), art. 71 § 1 (patent display by edict), art. 72 composition beyond
the count and the designation deadlines, art. 76 § 3 (minutes), art. 79 § 2 beyond the time limit, art. 83 the amount of the
reduction (discretionary), the content of the declarations.
-/

namespace Law.Acts.DL_45103_1963.P002

open Law
open Law.Prazos (addMonths ateFimEmJuizo)

/-- Amounts in escudos. -/
abbrev Escudos := Int

/-- Taxpayer groups of the contribuição industrial. -/
inductive Grupo | A | B | C
  deriving DecidableEq, Repr

/-- The same month and day one year later. -/
def umAnoDepois (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-! ## Art. 55: group B annual declaration -/

/-- Source: DL 45103/1963 [anexo] art. 55 a) b) (vigor 1965-06-12). Last day to file the modelo n.º 3 in `ano`: 15 April with
regularly organised accounts, otherwise the end of February. -/
def art55_ultimoDia (contabilidadeOrganizada : Bool) (ano : Nat) : Date :=
  if contabilidadeOrganizada then ⟨ano, 4, 15⟩ else ⟨ano, 2, Date.daysInMonth ano 2⟩

/-- Source: DL 45103/1963 [anexo] art. 55 a) b) (vigor 1965-06-12). A filing on `d` is in time: in February without regular
accounts, up to 15 April with them (filing year `ano`). -/
def art55_emTempo (contabilidadeOrganizada : Bool) (ano : Nat) (d : Date) : Bool :=
  if contabilidadeOrganizada then decide (d.y = ano ∧ d ≤ ⟨ano, 4, 15⟩)
  else decide (d.y = ano ∧ d.m = 2)

/-- Source: DL 45103/1963 [anexo] art. 55 § 1 (vigor 1965-06-12). If the activity ceases before the deadline ends, the declaration
is filed together with the cessation declaration of art. 58. -/
def art55_p1_conjuntaComArt58 (contabilidadeOrganizada : Bool) (cessacao : Date) : Bool :=
  decide (cessacao < art55_ultimoDia contabilidadeOrganizada cessacao.y)

/-! ## Art. 58: cessation of group B -/

/-- Situation of the real estate used in the activity. -/
inductive Imoveis | nenhum | proprios | alheios
  deriving DecidableEq, Repr

/-- Facts relevant to the cessation of a taxpayer that is not a company (art. 58 § 2). -/
structure Cessacao58 where
  imoveis : Imoveis
  deixouActosHabituais : Bool
  liquidouExistenciasEVendeuEquipamentos : Bool
  direitoDeUsoExtintoOuOutroDestino : Bool
  herancaIndivisaPartilhada : Bool
  transferenciaPropriedadeOuExploracao : Bool

/-- Source: DL 45103/1963 [anexo] art. 58 § 2 a) b) c) (vigor 1976-07-05). The circumstance that depends on who owns the
property: a) no property and habitual acts stopped, b) owner's property and stock/equipment sold, c) third-party property and
right of use extinguished or redirected. -/
def art58_p2_abc (c : Cessacao58) : Bool :=
  match c.imoveis with
  | .nenhum => c.deixouActosHabituais
  | .proprios => c.liquidouExistenciasEVendeuEquipamentos
  | .alheios => c.direitoDeUsoExtintoOuOutroDestino

/-- Source: DL 45103/1963 [anexo] art. 58 § 2 a)-e) (vigor 1976-07-05). Cessation of a taxpayer other than a regular company:
any of a)-c), the partition of the inheritance (d) or the transfer of property or exploitation (e). -/
def art58_p2_cessacaoVerificada (c : Cessacao58) : Bool :=
  art58_p2_abc c || c.herancaIndivisaPartilhada || c.transferenciaPropriedadeOuExploracao

/-- Source: DL 45103/1963 [anexo] art. 58 § 2 d) (vigor 1976-07-05). Stricter reading of "sem prejuízo do disposto nas alíneas
anteriores": the partition counts only if the a)-c) circumstance also holds. -/
def art58_p2_cessacaoVerificadaEstrita (c : Cessacao58) : Bool :=
  art58_p2_abc c || (c.herancaIndivisaPartilhada && art58_p2_abc c) || c.transferenciaPropriedadeOuExploracao

/-- Source: DL 45103/1963 [anexo] art. 58 § 1 § 2 (vigor 1976-07-05). Cessation is verified: for a regularly constituted company
only when the liquidator's or administrator's accounts are approved; for other taxpayers by § 2. -/
def art58_cessacaoVerificada (sociedadeRegularmenteConstituida contasAprovadas : Bool) (c : Cessacao58) : Bool :=
  if sociedadeRegularmenteConstituida then contasAprovadas else art58_p2_cessacaoVerificada c

/-- Source: DL 45103/1963 [anexo] art. 58 (vigor 1976-07-05). Last day to file the modelo n.º 3 after total cessation. -/
def art58_ultimoDia (cessacao : Date) : Date := cessacao.addDays 30

/-- Source: DL 45103/1963 [anexo] art. 58 (vigor 1976-07-05). The cessation declaration is in time if filed within thirty days. -/
def art58_emTempo (cessacao d : Date) : Bool := decide (d ≤ art58_ultimoDia cessacao)

/-- Source: DL 45103/1963 [anexo] art. 58 § 3 (vigor 1976-07-05). A written communication to the local finance office is due when
a branch or other permanent representation, or premises in another concelho, cease without total cessation. -/
def art58_p3_comunicacaoDevida (filialOuRepresentacao instalacoesEmOutroConcelho cessacaoTotal : Bool) : Bool :=
  (filialOuRepresentacao || instalacoesEmOutroConcelho) && !cessacaoTotal

/-- Source: DL 45103/1963 [anexo] art. 58 § 3 (vigor 1976-07-05). The communication is in time within thirty days of the cessation. -/
def art58_p3_emTempo (cessacao d : Date) : Bool := decide (d ≤ cessacao.addDays 30)

/-! ## Arts. 60, 61, 62: group C -/

/-- Source: DL 45103/1963 [anexo] art. 60 § único (vigor 1900-01-01). Year of the first declaration: the next year, or the second
following civil year if the activity started in the last quarter. -/
def art60_anoDeclaracao (inicio : Date) : Nat :=
  if 10 ≤ inicio.m then inicio.y + 2 else inicio.y + 1

/-- Source: DL 45103/1963 [anexo] art. 60 (vigor 1900-01-01). The modelo n.º 5 is filed in the first ten days of January. -/
def art60_emTempo (inicio d : Date) : Bool :=
  decide (d.y = art60_anoDeclaracao inicio ∧ d.m = 1 ∧ 1 ≤ d.d ∧ d.d ≤ 10)

/-- Source: DL 45103/1963 [anexo] art. 60 (vigor 1900-01-01). Offices where the declaration is filed: that of each concelho or
bairro with an establishment, or the domicile's if there is none. -/
def art60_reparticoes {α : Type} (estabelecimentos : List α) (domicilio : α) : List α :=
  if estabelecimentos.isEmpty then [domicilio] else estabelecimentos

/-- Variation strictly above 20 %. -/
def variacaoSuperior20 (antes depois : Escudos) : Bool := decide ((depois - antes).natAbs * 100 > 20 * antes.natAbs)

/-- Facts of art. 61. -/
structure Facto61 where
  mudancaEstabelecimentoOuDomicilio : Bool
  alteracaoPessoasMaquinasOuVeiculos : Bool
  /-- (before, after) of the rent, occupation fee and annual sum of salaries. -/
  variacoes : List (Escudos × Escudos)

/-- Source: DL 45103/1963 [anexo] art. 61 a) b) c) (vigor 1900-01-01). A new declaration is due after a move, a change in people,
machines or vehicles, or a variation above 20 % in the rent, occupation fee or salaries. -/
def art61_factoGerador (f : Facto61) : Bool :=
  f.mudancaEstabelecimentoOuDomicilio || f.alteracaoPessoasMaquinasOuVeiculos
    || f.variacoes.any (fun p => variacaoSuperior20 p.1 p.2)

/-- Source: DL 45103/1963 [anexo] art. 61 § único (vigor 1900-01-01). Obligation in the year: a triggering fact, or an activity
of periodic or interpolated exercise (renewal every year). -/
def art61_obrigada (periodicoOuInterpolado : Bool) (f : Facto61) : Bool :=
  periodicoOuInterpolado || art61_factoGerador f

/-- Source: DL 45103/1963 [anexo] art. 61 (vigor 1900-01-01). Filing is in the first ten days of January of the year after the fact. -/
def art61_emTempo (anoDoFacto : Nat) (d : Date) : Bool :=
  decide (d.y = anoDoFacto + 1 ∧ d.m = 1 ∧ 1 ≤ d.d ∧ d.d ≤ 10)

/-- Source: DL 45103/1963 [anexo] art. 62 (vigor 1976-07-05). Total cessation in a concelho or bairro: the modelo n.º 5 is filed in the
thirty days immediately after. -/
def art62_emTempo (cessacao d : Date) : Bool := decide (cessacao < d ∧ d ≤ cessacao.addDays 30)

/-! ## Arts. 64, 66, 67, 69: information and fixing of the lucro tributável -/

/-- Source: DL 45103/1963 [anexo] art. 64 § 1 (vigor 1975-08-06). Group B: the information on the declarations of arts. 55 and
56 § único is given by 31 May; the others within 60 days after being filed. -/
def art64_p1_limite (declaracaoAnualArt55Ou56 : Bool) (ano : Nat) (apresentada : Date) : Date :=
  if declaracaoAnualArt55Ou56 then ⟨ano, 5, 31⟩ else apresentada.addDays 60

/-- Source: DL 45103/1963 [anexo] art. 64 § 2 (vigor 1975-08-06). Group C: the last declaration is informed by 10 February, or in
the fifteen days after delivery in the case of art. 62. -/
def art64_p2_limite (casoArt62 : Bool) (ano : Nat) (entregue : Date) : Date :=
  if casoArt62 then entregue.addDays 15 else ⟨ano, 2, 10⟩

/-- Source: DL 45103/1963 [anexo] art. 66 a) (vigor 1975-08-06). The chief of the finance office fixes the lucro tributável of a
group B taxpayer as proveitos minus custos, when he must presume that profits were obtained. -/
def art66_a_lucroFixado (presumeLucro : Bool) (proveitos custos : Escudos) : Option Escudos :=
  if presumeLucro then some (proveitos - custos) else none

/-- Source: DL 45103/1963 [anexo] art. 66 b) (vigor 1975-08-06). Group C: the chief fixes the result obtainable in normal
conditions of production and market, when he must conclude the taxpayer could have obtained profit. -/
def art66_b_lucroFixado (concluiPodiaTerObtido : Bool) (resultadoNormal : Escudos) : Option Escudos :=
  if concluiPodiaTerObtido then some resultadoNormal else none

/-- Source: DL 45103/1963 [anexo] art. 66 § 1 (vigor 1975-08-06). The chief must give reasons when the lucro fixed differs from the
one indicated by the inspection services. -/
def art66_p1_deveFundamentar (fixado indicadoPelaFiscalizacao : Escudos) : Bool :=
  decide (fixado ≠ indicadoPelaFiscalizacao)

/-- Source: DL 45103/1963 [anexo] art. 66 § 2 (vigor 1975-08-06). For group B without regular accounts and for group C, each
person's normal remuneration of work (taxpayer and unpaid relatives) counted may not exceed 30000$00 a year. -/
def art66_p2_remuneracaoAdmissivel (g : Grupo) (contabilidadeOrganizada : Bool) (remuneracoes : List Escudos) : Bool :=
  match g with
  | .B => contabilidadeOrganizada || remuneracoes.all (fun r => decide (r ≤ 30000))
  | .C => remuneracoes.all (fun r => decide (r ≤ 30000))
  | .A => true

/-- Source: DL 45103/1963 [anexo] art. 67 (vigor 1975-08-06). A group C lucro tributável may be changed only with grounded reasons
to admit that it could have varied by more than 25 % (of the lucro) or by more than 25000$00. -/
def art67_podeAlterar (fundadasRazoes : Bool) (lucro variacaoAdmitida : Escudos) : Bool :=
  fundadasRazoes && (decide (variacaoAdmitida.natAbs * 100 > 25 * lucro.natAbs) || decide (variacaoAdmitida.natAbs > 25000))

/-- Source: DL 45103/1963 [anexo] art. 67 (vigor 1975-08-06). Conjunctive reading ("e"): both thresholds must be exceeded. -/
def art67_podeAlterarConjuntiva (fundadasRazoes : Bool) (lucro variacaoAdmitida : Escudos) : Bool :=
  fundadasRazoes && (decide (variacaoAdmitida.natAbs * 100 > 25 * lucro.natAbs) && decide (variacaoAdmitida.natAbs > 25000))

/-- Source: DL 45103/1963 [anexo] art. 69 (vigor 1975-08-06). Last day to conclude the fixing of the lucros tributáveis in `ano`:
30 June for group B, 28 February for group C. -/
def art69_limite (g : Grupo) (ano : Nat) : Option Date :=
  match g with
  | .B => some ⟨ano, 6, 30⟩
  | .C => some ⟨ano, 2, 28⟩
  | .A => none

/-- Source: DL 45103/1963 [anexo] art. 69 § único (vigor 1975-08-06). On cessation the fixing is made within ninety days of the
filing of the declarations. -/
def art69_p_limiteCessacao (apresentacaoDeclaracoes : Date) : Date := apresentacaoDeclaracoes.addDays 90

/-! ## Arts. 70, 71: complaint -/

/-- Source: DL 45103/1963 [anexo] art. 70 § 1 (vigor 1976-07-05). The complaint is summarily rejected unless it states grounds and
indicates proveitos, custos and lucro (group B) or the lucro (group C). -/
def art70_p1_requisitos (g : Grupo) (fundamentos indicaProveitosCustosELucro indicaLucro : Bool) : Bool :=
  fundamentos && (match g with | .B => indicaProveitosCustosELucro | .C => indicaLucro | .A => true)

/-- How far the complaint is upheld. -/
inductive Procedencia | nenhuma | parcial | total
  deriving DecidableEq, Repr

/-- What happens to a complaint. -/
inductive Seguimento70 | rejeitadaLiminarmente | revistaPeloChefe | remetidaAComissao
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 70 § 1 § 2 § 4 (vigor 1976-07-05). Outcome: rejected if the requirements fail; revised by the
chief if upheld in full, or in part and the taxpayer accepts; sent to the commission if not upheld, or if upheld in part and
the taxpayer does not accept. -/
def art70_seguimento (requisitosCumpridos : Bool) (p : Procedencia) (contribuinteAceita : Bool) : Seguimento70 :=
  if !requisitosCumpridos then .rejeitadaLiminarmente
  else match p with
    | .total => .revistaPeloChefe
    | .parcial => if contribuinteAceita then .revistaPeloChefe else .remetidaAComissao
    | .nenhuma => .remetidaAComissao

/-- Source: DL 45103/1963 [anexo] art. 70 § 2 (vigor 1976-07-05). The chief decides within twenty days of the complaint. -/
def art70_p2_ultimoDia (apresentacao : Date) : Date := apresentacao.addDays 20

/-- Source: DL 45103/1963 [anexo] art. 70 § 3 (vigor 1976-07-05). Notification by registered letter is deemed made on the day the
acknowledgement of receipt is signed. -/
def art70_p3_dataNotificacao (dataAssinaturaAviso : Date) : Date := dataAssinaturaAviso

/-- Source: DL 45103/1963 [anexo] art. 70 § 4 (vigor 1976-07-05). The taxpayer who does not accept says so in writing within the eight
days after notification. -/
def art70_p4_ultimoDiaComunicacao (notificacao : Date) : Date := notificacao.addDays 8

/-- Source: DL 45103/1963 [anexo] art. 70 § 4 (vigor 1976-07-05). The chief sends the complaint to the commission within five days
of receiving the communication. -/
def art70_p4_ultimoDiaEnvio (recepcaoComunicacao : Date) : Date := recepcaoComunicacao.addDays 5

/-- Source: DL 45103/1963 [anexo] art. 71 a) b) (vigor 1975-08-06). Complaint window in `ano`: 1-15 July (group B), 1-15 March (group C). -/
def art71_janela (g : Grupo) (ano : Nat) : Option (Date × Date) :=
  match g with
  | .B => some (⟨ano, 7, 1⟩, ⟨ano, 7, 15⟩)
  | .C => some (⟨ano, 3, 1⟩, ⟨ano, 3, 15⟩)
  | .A => none

/-- Source: DL 45103/1963 [anexo] art. 71 a) b) (vigor 1975-08-06). A complaint on `d` is in time. -/
def art71_emTempo (g : Grupo) (ano : Nat) (d : Date) : Bool :=
  match art71_janela g ano with
  | some (i, f) => decide (i ≤ d ∧ d ≤ f)
  | none => false

/-- Source: DL 45103/1963 [anexo] art. 71 c) (vigor 1975-08-06). After cessation (art. 69 § único) the complaint is filed in the fifteen
days immediately after notification. -/
def art71_c_emTempo (notificacao d : Date) : Bool := decide (notificacao < d ∧ d ≤ notificacao.addDays 15)

/-- Source: DL 45103/1963 [anexo] art. 71 § 2 (vigor 1975-08-06). During the complaint window any taxpayer may see the lucros of those
in the same or similar activity. -/
def art71_p2_podeConsultar (g : Grupo) (ano : Nat) (d : Date) (mesmaOuAnalogaActividade : Bool) : Bool :=
  art71_emTempo g ano d && mesmaOuAnalogaActividade

/-! ## Arts. 72, 75, 76: the district commission -/

/-- Source: DL 45103/1963 [anexo] art. 72 (vigor 1975-08-06). Members who can take part: president and Fazenda delegate, plus up to
two trade delegates actually designated. -/
def art72_membros (delegadosDosContribuintesDesignados : Nat) : Nat := 2 + min 2 delegadosDosContribuintesDesignados

/-- Source: DL 45103/1963 [anexo] art. 72 § 1 (vigor 1975-08-06). The delegates are communicated to the finance directions by 15
December of the year before the commission is constituted. -/
def art72_p1_ultimoDia (anoDaComissao : Nat) : Date := ⟨anoDaComissao - 1, 12, 15⟩

/-- Source: DL 45103/1963 [anexo] art. 72 § 2 (vigor 1975-08-06). The junta distrital is notified to designate the delegates when there is
no representative body or it did not communicate in time. -/
def art72_p2_notificaJunta (haOrganismoRepresentativo comunicouEmPrazo : Bool) : Bool :=
  !haOrganismoRepresentativo || !comunicouEmPrazo

/-- Source: DL 45103/1963 [anexo] art. 72 § 2 (vigor 1975-08-06). The junta designates within eight days of notification. -/
def art72_p2_ultimoDia (notificacao : Date) : Date := notificacao.addDays 8

/-- Source: DL 45103/1963 [anexo] art. 75 (vigor 1975-08-06). Latest date to appreciate and return complaints: 31 August (group B)
or 10 May (group C) of the year of filing, except in the cases of arts. 58 and 62, where no date is fixed. -/
def art75_limite (g : Grupo) (ano : Nat) (casoArt58Ou62 : Bool) : Option Date :=
  if casoArt58Ou62 then none
  else match g with
    | .B => some ⟨ano, 8, 31⟩
    | .C => some ⟨ano, 5, 10⟩
    | .A => none

/-- Source: DL 45103/1963 [anexo] art. 75 § único (vigor 1975-08-06). Ceiling, in escudos times milli-percent, of the surcharge for
costs on the principal colecta: 5 % when the complaint is wholly rejected, nothing otherwise. -/
def art75_p_agravamentoMaximo (colecta : Escudos) (totalmenteDesatendida : Bool) : Int :=
  if totalmenteDesatendida then colecta * 5000 else 0

/-- Source: DL 45103/1963 [anexo] art. 75 § único (vigor 1975-08-06). A surcharge (escudos times milli-percent) is admissible if it
is between zero and the ceiling. -/
def art75_p_agravamentoAdmissivel (colecta : Escudos) (totalmenteDesatendida : Bool) (agravamento : Int) : Bool :=
  decide (0 ≤ agravamento ∧ agravamento ≤ art75_p_agravamentoMaximo colecta totalmenteDesatendida)

/-- Source: DL 45103/1963 [anexo] art. 76 (vigor 1975-08-06). A resolution passes by majority of the votes cast (including the
president's), the president's vote deciding a tie. -/
def art76_aprovada (presidenteAFavor : Bool) (favor contra : Nat) : Bool :=
  decide (favor > contra ∨ (favor = contra ∧ presidenteAFavor = true))

/-- Source: DL 45103/1963 [anexo] art. 76 § 1 (vigor 1975-08-06). A delegate of the contribuintes takes part only in matters of the
activity he represents; in a mixed establishment, only the delegate of the branch exercised on the larger scale. -/
def art76_p1_delegadoIntervem {α : Type} [DecidableEq α] (representado : α) (ramosDoEstabelecimento : List α)
    (ramoPredominante : α) : Bool :=
  decide (representado ∈ ramosDoEstabelecimento) &&
    (decide (ramosDoEstabelecimento.length ≤ 1) || decide (representado = ramoPredominante))

/-- Source: DL 45103/1963 [anexo] art. 76 § 2 (vigor 1975-08-06). The absence of a trade delegate does not invalidate the commission's
work when he was not designated, or was designated and duly convened. -/
def art76_p2_ausenciaNaoInvalida (designado convocadoDevidamente : Bool) : Bool :=
  !designado || convocadoDevidamente

/-! ## Arts. 78, 79: appeal and revision -/

/-- Source: DL 45103/1963 [anexo] art. 78 e § único (vigor 1975-08-06). The fixed lucro can be challenged only for omission of legal
formalities, by appeal to the tax court of first instance within a year of the decision (no suspensive effect). -/
def recursoAdmissivel78 (preteridasFormalidades : Bool) (decisao interposicao : Date) : Bool :=
  preteridasFormalidades && decide (decisao ≤ interposicao) &&
    ateFimEmJuizo (addMonths decisao 12) interposicao

/-- The year ends on 2 August 1977, in the judicial holidays: the last day is 1 September. -/
example : [⟨1977, 9, 1⟩, ⟨1977, 9, 2⟩].map (recursoAdmissivel78 true ⟨1976, 8, 2⟩) =
    [true, false] := by decide +kernel

/-- Source: DL 45103/1963 [anexo] art. 79 e § 1 (vigor 1975-08-06). A request to the director-general for revision, for grave or
notorious injustice, is well founded in form if grounded and filed within a year of the decision. -/
def art79_pedidoAdmissivel (injusticaGraveOuNotoria fundamentado : Bool) (decisao pedido : Date) : Bool :=
  injusticaGraveOuNotoria && fundamentado && decide (decisao ≤ pedido ∧ pedido ≤ umAnoDepois decisao)

/-- Source: DL 45103/1963 [anexo] art. 79 § 2 (vigor 1975-08-06). The director-general may order revision ex officio, within the same
year, when there was concrete harm to the Fazenda Nacional. -/
def art79_p2_oficiosaAdmissivel (prejuizoParaFazenda : Bool) (decisao ordem : Date) : Bool :=
  prejuizoParaFazenda && decide (decisao ≤ ordem ∧ ordem ≤ umAnoDepois decisao)

/-- Source: DL 45103/1963 [anexo] art. 79 § 3 (vigor 1975-08-06). The lucro is corrected only if the difference exceeds both 5000$00
and 25 % of the lucro found on revision. -/
def art79_p3_hasCorreccao (anterior revisto : Escudos) : Bool :=
  let dif : Int := (revisto - anterior).natAbs
  decide (dif > 5000) && decide (dif * 100 > 25 * revisto)

/-- Source: DL 45103/1963 [anexo] art. 79 § 4 (vigor 1975-08-06). After a revision by the chief of the finance office, the taxpayer
may complain within fifteen days of notification. -/
def art79_p4_ultimoDiaReclamacao (notificacao : Date) : Date := notificacao.addDays 15

/-! ## Arts. 80, 82, 83: rate -/

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Normal rate, 15 %. -/
def art80_taxaBase : Rate := 15000

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Increased rate, 18 %. -/
def art80_taxaAgravada : Rate := 18000

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Part (in centi-escudos) taxed at 18 %: that above 105 % of the previous
year's matéria colectável, when the current one exceeds 100000$00. -/
def art80_parteAgravada (m anterior : Escudos) : Int :=
  if m > 100000 ∧ 100 * m > 105 * anterior then 100 * m - 105 * anterior else 0

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Alternative reading: when the matéria colectável exceeds 105 % of
the previous year's (and 100000$00), the whole excess over the previous year's is taxed at 18 %. -/
def art80_parteAgravadaAlt (m anterior : Escudos) : Int :=
  if m > 100000 ∧ 100 * m > 105 * anterior then 100 * (m - anterior) else 0

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Colecta (unit 10^-7 escudo) with rates `normal` and `agravada` and
`parte` centi-escudos at the higher rate. -/
def art80_colectaCom (normal agravada : Rate) (m : Escudos) (parte : Int) : Int :=
  normal * (100 * m - parte) + agravada * parte

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Contribuição industrial on matéria colectável `m`, main reading. -/
def art80_colecta (m anterior : Escudos) : Int :=
  art80_colectaCom art80_taxaBase art80_taxaAgravada m (art80_parteAgravada m anterior)

/-- Source: DL 45103/1963 [anexo] art. 80 (vigor 1976-07-05). Contribuição industrial, alternative reading. -/
def art80_colectaAlt (m anterior : Escudos) : Int :=
  art80_colectaCom art80_taxaBase art80_taxaAgravada m (art80_parteAgravadaAlt m anterior)

/-- Source: DL 45103/1963 [anexo] art. 82 § único (vigor 1900-01-01). The fifteen years start at the end of the art. 18 n.º 2 exemption
if there was one, otherwise at the first year of exploitation after the declaration of tourist utility. -/
def art82_inicio (fimIsencao : Option Date) (inicioPrimeiroAnoExploracao : Date) : Date :=
  fimIsencao.getD inicioPrimeiroAnoExploracao

/-- Source: DL 45103/1963 [anexo] art. 82 (vigor 1900-01-01). Hotel companies declared of tourist utility have the art. 80 rates
halved for fifteen years from `inicio`. -/
def art82_beneficia (utilidadeTuristica : Bool) (inicio d : Date) : Bool :=
  utilidadeTuristica && decide (inicio ≤ d ∧ d < ⟨inicio.y + 15, inicio.m, inicio.d⟩)

/-- Source: DL 45103/1963 [anexo] art. 82 (vigor 1900-01-01). Colecta (unit 10^-7 escudo) of such a company: rates 7,5 % and 9 %
while the benefit lasts, art. 80 otherwise. -/
def art82_colecta (beneficia : Bool) (m anterior : Escudos) : Int :=
  if beneficia then art80_colectaCom (art80_taxaBase / 2) (art80_taxaAgravada / 2) m (art80_parteAgravada m anterior)
  else art80_colecta m anterior

/-- Source: DL 45103/1963 [anexo] art. 83 (vigor 1900-01-01). The Minister may reduce the rate only with a grounded opinion of the
DGCI, after hearing the Ministry of Economy, for an eligible company (rural disadvantaged region, local-resource industry or
decentralisation, each a judgment input), and only in the first ten years of exploitation. -/
def art83_reducaoPossivel (parecerFundamentadoDGCI ouvidoEconomia empresaEmRegiaoRural industriaRecursosLocais descentralizacao : Bool)
    (inicioExploracao d : Date) : Bool :=
  parecerFundamentadoDGCI && ouvidoEconomia && (empresaEmRegiaoRural || industriaRecursosLocais || descentralizacao)
    && decide (inicioExploracao ≤ d ∧ d < ⟨inicioExploracao.y + 10, inicioExploracao.m, inicioExploracao.d⟩)

/-- Source: DL 45103/1963 [anexo] art. 83 (vigor 1900-01-01). A reduced rate is a reduction: not negative and not above the rate. -/
def art83_taxaReduzidaValida (taxa reduzida : Rate) : Bool := decide (0 ≤ reduzida ∧ reduzida ≤ taxa)

/-! ## Arts. 84, 85, 87: liquidation -/

/-- Who makes the liquidation. -/
inductive Liquidante | contribuinte | reparticaoDeFinancas
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 84 (vigor 1976-07-05). Group A liquidates in modelo n.º 2 if filed in the legal deadline or the
fifteen days after; the finance office does it otherwise; groups B and C are always liquidated by the office. -/
def art84_liquidante (g : Grupo) (fimDoPrazoLegal : Date) (declaracaoApresentada : Option Date) : Liquidante :=
  match g with
  | .A =>
    match declaracaoApresentada with
    | some d => if d ≤ fimDoPrazoLegal.addDays 15 then .contribuinte else .reparticaoDeFinancas
    | none => .reparticaoDeFinancas
  | _ => .reparticaoDeFinancas

/-- Source: DL 45103/1963 [anexo] art. 85 a) 1.º (vigor 1976-07-05). Base of the provisional liquidation of group A made by the
taxpayer: the declaration, except insurers under the special process (art. 27 § 1), for whom it is 50 % of the matéria
colectável of the nearest year determined. -/
def art85_a1_base (declarada : Escudos) (seguradoraProcessoEspecial : Bool) (anoMaisProximo : Escudos) : Escudos :=
  if seguradoraProcessoEspecial then anoMaisProximo / 2 else declarada

/-- Source: DL 45103/1963 [anexo] art. 85 a) 2.º (vigor 1976-07-05). Without a declaration: liquidation by 20 June of the year after
the one concerned, on the whole matéria colectável of the nearest year determined. -/
def art85_a2_limite (anoDaContribuicao : Nat) : Date := ⟨anoDaContribuicao + 1, 6, 20⟩

/-- Source: DL 45103/1963 [anexo] art. 85 a) 2.º (vigor 1976-07-05). Base: the whole matéria colectável of the nearest year. -/
def art85_a2_base (anoMaisProximo : Escudos) : Escudos := anoMaisProximo

/-- Source: DL 45103/1963 [anexo] art. 85 b) (vigor 1976-07-05). Group B: provisional liquidation by 15 December of the year concerned. -/
def art85_b_limite (ano : Nat) : Date := ⟨ano, 12, 15⟩

/-- Source: DL 45103/1963 [anexo] art. 85 b) (vigor 1976-07-05). Group B: base is 50 % of the previous year's lucro tributável. -/
def art85_b_base (lucroAnoAnterior : Escudos) : Escudos := lucroAnoAnterior / 2

/-- Source: DL 45103/1963 [anexo] art. 85 § único (vigor 1976-07-05). The correction is due by the first 15 September after the
provisional liquidation. -/
def art85_p_correccao (liquidacao : Date) : Date :=
  if liquidacao < ⟨liquidacao.y, 9, 15⟩ then ⟨liquidacao.y, 9, 15⟩ else ⟨liquidacao.y + 1, 9, 15⟩

/-- Source: DL 45103/1963 [anexo] art. 85 § único (vigor 1976-07-05). Difference at the correction: positive is collected, negative
is annulled. -/
def art85_p_diferenca (definitiva provisoria : Escudos) : Escudos := definitiva - provisoria

/-- Source: DL 45103/1963 [anexo] art. 87 (vigor 1976-07-05). Group C: liquidation by 20 June each year, on the previous year's lucro. -/
def art87_limite (ano : Nat) : Date := ⟨ano, 6, 20⟩

/-- Source: DL 45103/1963 [anexo] art. 87 (vigor 1976-07-05). Group C: the base is the previous year's lucro tributável. -/
def art87_base (lucroAnoAnterior : Escudos) : Escudos := lucroAnoAnterior

/-! ## Arts. 93, 94: interest and limitation -/

/-- Source: DL 45103/1963 [anexo] art. 93 § único (vigor 1975-08-06). Days of delay: from the end of the deadline to the date the
failure is made good. -/
def art93_dias (termoDoPrazo suprimento : Date) : Nat := suprimento.toDays - termoDoPrazo.toDays

/-- Source: DL 45103/1963 [anexo] art. 93 (vigor 1975-08-06). Numerator of the interest at 12 % a year, counted day by day, on the
contribution whose liquidation was delayed by the taxpayer's fault (escudos times milli-percent times days; divide by the days
of the year and by 100000 for escudos). -/
def art93_juroNumerador (imputavelAoContribuinte : Bool) (contribuicaoRetardada : Escudos) (dias : Nat) : Int :=
  if imputavelAoContribuinte then contribuicaoRetardada * 12000 * dias else 0

/-- Source: DL 45103/1963 [anexo] art. 94 (vigor 1900-01-01). The contribution can be liquidated only in the five years following the
year of the lucro tributável. -/
def art94_liquidavel (anoDoLucro : Nat) (liquidacao : Date) : Bool :=
  decide (anoDoLucro < liquidacao.y ∧ liquidacao.y ≤ anoDoLucro + 5)

/-! ## Theorems -/

theorem art55_fevereiro_antes_de_abril (ano : Nat) :
    art55_ultimoDia false ano < art55_ultimoDia true ano := by
  show (art55_ultimoDia false ano).key < (art55_ultimoDia true ano).key
  simp only [art55_ultimoDia, Date.key, if_true, Bool.false_eq_true, if_false]
  have : Date.daysInMonth ano 2 ≤ 29 := by
    simp only [Date.daysInMonth]; split <;> omega
  omega

/-- A taxpayer who is accountless files in February; it is the only month allowed. -/
theorem art55_sem_contabilidade_so_fevereiro (ano : Nat) (d : Date)
    (h : art55_emTempo false ano d = true) : d.m = 2 := by
  simp [art55_emTempo] at h
  exact h.2

/-- The stricter and the main reading of art. 58 § 2 d) differ exactly when the inheritance is partitioned and nothing
else holds. -/
theorem art58_leituras_diferem :
    ∃ c : Cessacao58, art58_p2_cessacaoVerificada c = true ∧ art58_p2_cessacaoVerificadaEstrita c = false :=
  ⟨⟨.alheios, false, false, false, true, false⟩, by decide, by decide⟩

theorem art58_estrita_implica_geral (c : Cessacao58) :
    art58_p2_cessacaoVerificadaEstrita c = true → art58_p2_cessacaoVerificada c = true := by
  unfold art58_p2_cessacaoVerificadaEstrita art58_p2_cessacaoVerificada
  cases art58_p2_abc c <;> cases c.herancaIndivisaPartilhada <;> cases c.transferenciaPropriedadeOuExploracao <;> simp

/-- Art. 60: an activity begun on 30 September 1963 is declared in January 1964, one begun the next day only in January 1965. -/
theorem art60_degrau_ultimo_trimestre :
    art60_anoDeclaracao ⟨1963, 9, 30⟩ = 1964 ∧ art60_anoDeclaracao ⟨1963, 10, 1⟩ = 1965 := by decide

theorem art60_nunca_no_ano_do_inicio (inicio : Date) : inicio.y < art60_anoDeclaracao inicio := by
  unfold art60_anoDeclaracao; split <;> omega

/-- Art. 61 c): exactly 20 % does not trigger, one escudo more does. -/
theorem art61_vinte_por_cento :
    variacaoSuperior20 100000 120000 = false ∧ variacaoSuperior20 100000 120001 = true ∧
    variacaoSuperior20 100000 80000 = false ∧ variacaoSuperior20 100000 79999 = true := by decide

/-- Art. 62: the day of cessation itself is outside the thirty days; the thirtieth day after is inside. -/
theorem art62_primeiro_e_ultimo_dia :
    art62_emTempo ⟨1970, 3, 1⟩ ⟨1970, 3, 1⟩ = false ∧ art62_emTempo ⟨1970, 3, 1⟩ ⟨1970, 3, 31⟩ = true ∧
    art62_emTempo ⟨1970, 3, 1⟩ ⟨1970, 4, 1⟩ = false := by decide

/-- Art. 67: the disjunctive reading admits changes the conjunctive one does not (variation of 30000 on a lucro of 1000000 is
3 % but above 25000). -/
theorem art67_leituras_diferem :
    art67_podeAlterar true 1000000 30000 = true ∧ art67_podeAlterarConjuntiva true 1000000 30000 = false := by decide

theorem art67_conjuntiva_implica_disjuntiva (r : Bool) (l v : Int) :
    art67_podeAlterarConjuntiva r l v = true → art67_podeAlterar r l v = true := by
  unfold art67_podeAlterarConjuntiva art67_podeAlterar
  cases r <;> cases decide (v.natAbs * 100 > 25 * l.natAbs) <;> cases decide (v.natAbs > 25000) <;> simp

/-- Art. 69 and art. 71: the complaint window of group B starts the day after the fixing deadline; for group C only in years that
are not leap (29 February falls between). -/
theorem art69_71_continuidade :
    (art69_limite .B 1965).map (·.addDays 1) = (art71_janela .B 1965).map (·.1) ∧
    (art69_limite .C 1965).map (·.addDays 1) = (art71_janela .C 1965).map (·.1) ∧
    (art69_limite .C 1964).map (·.addDays 1) ≠ (art71_janela .C 1964).map (·.1) := by decide

/-- The calendar of group B is ordered: filing (15 April), information (31 May), fixing (30 June), complaint (1-15 July),
commission (31 August), correction of art. 85 (15 September). -/
theorem cadeia_grupoB (ano : Nat) :
    art55_ultimoDia true ano < art64_p1_limite true ano ⟨ano, 1, 1⟩ ∧
    art64_p1_limite true ano ⟨ano, 1, 1⟩ < ⟨ano, 6, 30⟩ ∧
    (⟨ano, 6, 30⟩ : Date) < ⟨ano, 7, 1⟩ ∧ (⟨ano, 7, 15⟩ : Date) < ⟨ano, 8, 31⟩ ∧
    (⟨ano, 8, 31⟩ : Date) < ⟨ano, 9, 15⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    (show Date.key _ < Date.key _; simp [art55_ultimoDia, art64_p1_limite, Date.key])

/-- Art. 85 b) and § único: a December liquidation of year `ano` is corrected on 15 September of the next year, after the
31 August limit of art. 75 for complaints filed in that year. -/
theorem art85_b_correccao_depois_de_art75 (ano : Nat) :
    art85_p_correccao (art85_b_limite ano) = ⟨ano + 1, 9, 15⟩ := by
  unfold art85_p_correccao art85_b_limite
  have : ¬ ((⟨ano, 12, 15⟩ : Date) < ⟨ano, 9, 15⟩) := by
    show ¬ (Date.key _ < Date.key _); simp [Date.key]
  simp [this]

/-- The calendar of group C is ordered: filing (10 January), information (10 February), fixing (28 February), complaint
(1-15 March), commission (10 May), liquidation (20 June, art. 87). -/
theorem cadeia_grupoC (ano : Nat) :
    (⟨ano, 1, 10⟩ : Date) < art64_p2_limite false ano ⟨ano, 1, 10⟩ ∧
    art64_p2_limite false ano ⟨ano, 1, 10⟩ < ⟨ano, 2, 28⟩ ∧
    (⟨ano, 2, 28⟩ : Date) < ⟨ano, 3, 1⟩ ∧ (⟨ano, 3, 15⟩ : Date) < ⟨ano, 5, 10⟩ ∧
    (⟨ano, 5, 10⟩ : Date) < art87_limite ano := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    (show Date.key _ < Date.key _; simp [art64_p2_limite, art87_limite, Date.key])

/-- Art. 76: when the president and the Fazenda delegate vote alike, their side prevails whatever the trade delegates
(`df` for, `dc` against, at most two take part) do. -/
theorem art76_presidente_e_fazenda (p : Bool) (df dc : Nat) (h : df + dc ≤ 2) :
    art76_aprovada p ((if p then 2 else 0) + df) ((if p then 0 else 2) + dc) = p := by
  cases p <;> simp [art76_aprovada] <;> omega

/-- Art. 76 § 2: with no trade delegate taking part, a split between president and Fazenda delegate goes the president's way. -/
theorem art76_sem_delegados_decide_o_presidente (p : Bool) :
    art76_aprovada p 1 1 = p := by
  cases p <;> simp [art76_aprovada]

/-- Art. 72: designated trade delegates never raise the membership above four. -/
theorem art72_no_maximo_quatro (n : Nat) : art72_membros n ≤ 4 := by unfold art72_membros; omega

/-- Art. 75 § único: a surcharge is never admissible when the complaint was not wholly rejected, except zero. -/
theorem art75_so_se_totalmente_desatendida (c a : Int) (h : art75_p_agravamentoAdmissivel c false a = true) : a = 0 := by
  simp [art75_p_agravamentoAdmissivel, art75_p_agravamentoMaximo] at h
  omega

/-- Art. 79 § 3: a difference of 5000$00 or less is never corrected, whatever the percentage. -/
theorem art79_p3_nunca_ate_5000 (anterior revisto : Int) (h : (revisto - anterior).natAbs ≤ 5000) :
    art79_p3_hasCorreccao anterior revisto = false := by
  unfold art79_p3_hasCorreccao
  simp only
  have : ¬ (((revisto - anterior).natAbs : Int) > 5000) := by omega
  simp [this]

/-- Art. 80: the 18 % limb has a cliff at 100000$00. With no previous matéria colectável, one escudo more than 100000$00 makes the
colecta jump by 3 % of the whole base (more than 3000 escudos, i.e. 3 * 10^10 units). -/
theorem art80_degrau : art80_colecta 100001 0 - art80_colecta 100000 0 > 3000 * 10000000 := by decide

/-- Art. 80: without exceeding 100000$00 the rate is a flat 15 %. -/
theorem art80_ate_100000_taxa_fixa (m anterior : Int) (h : m ≤ 100000) :
    art80_colecta m anterior = 15000 * (100 * m) := by
  unfold art80_colecta art80_parteAgravada art80_colectaCom
  have : ¬ (m > 100000 ∧ 100 * m > 105 * anterior) := fun hh => by omega
  simp [this, art80_taxaBase]

/-- Art. 80: the two readings of "parte que exceda ... em mais de 5%" give different colectas
(matéria colectável 300000 against 200000 the year before). -/
theorem art80_leituras_diferem : art80_colecta 300000 200000 < art80_colectaAlt 300000 200000 := by decide

/-- Art. 80: the alternative reading never gives less tax than the main one. -/
theorem art80_alt_nao_menor (m anterior : Int) (h : 0 ≤ anterior) :
    art80_colecta m anterior ≤ art80_colectaAlt m anterior := by
  unfold art80_colecta art80_colectaAlt art80_parteAgravada art80_parteAgravadaAlt art80_colectaCom
    art80_taxaBase art80_taxaAgravada
  split <;> omega

/-- Art. 80: with the main reading and the previous year known, colecta never decreases when the matéria colectável grows
inside the range above 100000$00. -/
theorem art80_monotona_acima_de_100000 (m n anterior : Int) (h1 : 100000 < m) (h2 : m ≤ n) :
    art80_colecta m anterior ≤ art80_colecta n anterior := by
  unfold art80_colecta art80_parteAgravada art80_colectaCom art80_taxaBase art80_taxaAgravada
  have hn : n > 100000 := by omega
  by_cases h3 : 100 * m > 105 * anterior <;> by_cases h4 : 100 * n > 105 * anterior <;>
    simp [h1, hn, h3, h4] <;> omega

/-- Art. 82: the halved rates give exactly half the art. 80 colecta when the same base is taxed (even units). -/
theorem art82_metade (m anterior : Int) :
    2 * art82_colecta true m anterior = art80_colecta m anterior := by
  unfold art82_colecta art80_colecta art80_colectaCom art80_taxaBase art80_taxaAgravada
  simp only [if_true]
  omega

/-- Art. 82: the benefit lasts fifteen years: the day before the fifteenth anniversary is in, the anniversary is out. -/
theorem art82_quinze_anos :
    art82_beneficia true ⟨1970, 1, 1⟩ ⟨1984, 12, 31⟩ = true ∧ art82_beneficia true ⟨1970, 1, 1⟩ ⟨1985, 1, 1⟩ = false := by decide

/-- Art. 84: a group A declaration filed on the sixteenth day after the deadline is liquidated by the office. -/
theorem art84_grupoA_prazo_mais_quinze :
    art84_liquidante .A ⟨1970, 3, 31⟩ (some ⟨1970, 4, 15⟩) = .contribuinte ∧
    art84_liquidante .A ⟨1970, 3, 31⟩ (some ⟨1970, 4, 16⟩) = .reparticaoDeFinancas := by decide

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> first | omega | (split <;> omega)

/-- Art. 85 § único: for a valid date the correction date is after the liquidation. -/
theorem art85_correccao_posterior (t : Date) (hv : t.valid = true) : t < art85_p_correccao t := by
  have hdm := daysInMonth_le t.y t.m
  have hd : t.d ≤ 31 ∧ t.m ≤ 12 := by
    simp [Date.valid] at hv
    omega
  unfold art85_p_correccao
  by_cases h : t < (⟨t.y, 9, 15⟩ : Date)
  · simp [h]
  · simp only [h, if_false]
    have h' : ¬ (t.key < (⟨t.y, 9, 15⟩ : Date).key) := h
    show t.key < Date.key ⟨t.y + 1, 9, 15⟩
    simp only [Date.key] at h' ⊢
    omega

/-- Arts. 85, 87 and 94: the liquidation of year `ano` (group B in December, group C in June, both on the profit of the previous
year) lies in the five-year window of art. 94. -/
theorem liquidacoes_dentro_do_prazo_art94 (ano : Nat) (h : 1 ≤ ano) :
    art94_liquidavel (ano - 1) (art85_b_limite ano) = true ∧ art94_liquidavel (ano - 1) (art87_limite ano) = true := by
  simp [art94_liquidavel, art85_b_limite, art87_limite]
  omega

/-- Art. 94: the window is open for exactly five years after the year of the profit. -/
theorem art94_cinco_anos :
    art94_liquidavel 1970 ⟨1975, 12, 31⟩ = true ∧ art94_liquidavel 1970 ⟨1976, 1, 1⟩ = false := by decide

/-- Art. 93: interest grows with the days of delay and is zero when the delay is not the taxpayer's fault. -/
theorem art93_monotono (c : Int) (h : 0 ≤ c) (d e : Nat) (hde : d ≤ e) :
    art93_juroNumerador true c d ≤ art93_juroNumerador true c e := by
  unfold art93_juroNumerador
  simp only [if_true]
  have : (d : Int) ≤ e := by omega
  have := Int.mul_le_mul_of_nonneg_left this (Int.mul_nonneg h (by decide : (0:Int) ≤ 12000))
  simpa [Int.mul_assoc] using this

theorem art93_sem_culpa (c : Int) (d : Nat) : art93_juroNumerador false c d = 0 := rfl

end Law.Acts.DL_45103_1963.P002
