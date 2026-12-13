import Law.Common
import Law.Prazos.Counting

/-!
# DL 69/2011 (annexes II and III): accessory sanctions, fine proceeds, notarial mentions, publication, bonds, InCI bodies

## Articles formalized
Annex II (Regime jurídico da mediação imobiliária, sanctions and final provisions): 45 (accessory sanctions and
their two-year cap), 48 (split of fine proceeds), 50 (special mentions in deeds, penal consequence, monthly
notarial reporting), 52 n.ºs 3 and 4 (publication of sanctions and for how long), 55 (return of the old bond),
58 (entry into force).
Annex III (statutes of the InCI, I. P.): 5 (conselho directivo: composition, extraordinary meetings, urgency acts),
6 (conselho consultivo: meetings, quorum, majority, mandate), 8 (technical commissions: term, quorum, majority),
14 n.º 2 b) (own revenue from fines), 25 (option for the individual employment contract).

## Modelling choices and readings
* Dates are `Law.Date`; periods in months use `Law.Prazos.addMonths` (corresponding day), periods in days are nominal
  (last day = trigger + n). A period "has elapsed" on the day after its last day, so something kept "until the
  elapse of" a period is kept while `today ≤ last day`.
* Facts left to judgment ("gravidade da infracção", "indícios") are `Bool` inputs. Amounts of the fine are not in
  these articles; only the split of proceeds is encoded, in the exact unit of `Law.scaled` (10⁻⁵ cent), since the
  statute gives no rounding rule.
* Art. 6 n.º 9 and art. 8 n.º 8 ask for "metade dos seus membros" present, "incluindo" the president. Whether the
  members who have no vote (conselho directivo members in the consultivo, art. 6 n.º 3; the president of a commission,
  art. 8 n.º 2) count among "membros" is not said. The quorum is therefore parameterised by the headcount taken as
  the base, and `quorum_leituras` gives an exact case where the two readings differ.
* "Maioria de votos" is read as more votes in favour than against (abstentions do not count). With no casting vote
  given to anyone, a tie means no deliberation (`empate_nao_aprova`).
* Art. 52 n.º 4 c): "o decurso do prazo de duração das mesmas ou o seu levantamento ou revogação" is read as whichever
  of the two comes first.
* Art. 55 n.º 1 a): "um ano sobre a data de entrada em vigor … ou sobre a data da cessação da respectiva actividade,
  se esta ocorrer em momento anterior" is read as: the year runs from the earlier of the two dates. Entry into force is
  derived from art. 58 (30 days after publication).
* Art. 50 n.º 3: "até ao dia 15 de cada mês" does not say which month's deeds are covered; only the day-of-month
  limit is encoded.
* Art. 25 n.º 1: the option period runs from the notification or, when there are no selection methods, from the
  publication of the lists; the start day is not counted.

## Findings
None. Art. 5 n.º 4 c) (the conselho directivo applies fines) and art. 46 n.º 2 of annex II (its president applies them)
are not in conflict: n.º 4 is "sem prejuízo de outras competências … por lei". Art. 48 (annex II) and art. 14 n.º 2 b)
(annex III) give the same 60/40 split (`coimas_repartos_coincidem`).

## Left out
Art. 46 (competence; triaged), annex III art. 6 n.º 2 (list of members), n.º 7 (powers of the conselho), art. 5 n.º 4
(list of powers), art. 8 n.ºs 1-3, 5-7 and 9 (composition, secretary, attendance fees: no decidable condition),
art. 14 n.ºs 1, 2 a), c)-h), 3 and 4 (list of revenues, reference to execução fiscal).
-/

namespace Law.Acts.DL_69_2011.P003

open Law.Prazos (addMonths)

/-! ## Annex II art. 45 — accessory sanctions -/

/-- The three accessory sanctions of art. 45 n.º 1. -/
inductive SancaoAcessoria
  | encerramentoEstabelecimento
  | interdicaoActividade
  | privacaoFeirasMercados
  deriving DecidableEq, Repr

/-- Who may be sanctioned. -/
inductive Agente
  | empresaMediacao
  | angariador
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo2] art. 45 n.º 1 (vigor 1900-01-01). An accessory sanction may be applied to an estate
agency or a property canvasser when the gravity of the offence justifies it; any of the three listed sanctions. -/
def podeAplicarSancao (gravidadeJustifica : Bool) (a : Agente) (_ : SancaoAcessoria) : Bool :=
  gravidadeJustifica && a != .outro

/-- Source: DL 69/2011 [anexo2] art. 45 n.º 2 (vigor 1900-01-01). Last day of an accessory sanction of `meses` months
counted from the final conviction decision. -/
def fimSancao (decisaoDefinitiva : Date) (meses : Nat) : Date := addMonths decisaoDefinitiva meses

/-- Source: DL 69/2011 [anexo2] art. 45 n.º 2 (vigor 1900-01-01). The duration is at most two years from the final
decision: the sanction ends no later than 24 months after it. -/
def duracaoSancaoValida (decisaoDefinitiva : Date) (meses : Nat) : Bool :=
  fimSancao decisaoDefinitiva meses ≤ fimSancao decisaoDefinitiva 24

/-- Day-of-month bound used in `addMonths_mono`. -/
theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- `addMonths` never moves a date backwards when more months are added (for a real month 1..12 or any month, since
only `m - 1` is used). -/
theorem addMonths_mono (t : Date) {k k' : Nat} (hk : k ≤ k') :
    (addMonths t k).key ≤ (addMonths t k').key := by
  have h1 := daysInMonth_le (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)
  have h2 := daysInMonth_le (t.y + (t.m - 1 + k') / 12) ((t.m - 1 + k') % 12 + 1)
  unfold addMonths Date.key
  simp only
  by_cases hq : (t.m - 1 + k) / 12 = (t.m - 1 + k') / 12
  · by_cases hr : (t.m - 1 + k) % 12 = (t.m - 1 + k') % 12
    · rw [hq, hr]; omega
    · have : (t.m - 1 + k) % 12 < (t.m - 1 + k') % 12 := by omega
      have := Nat.min_le_right t.d (Date.daysInMonth (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1))
      omega
  · have := Nat.min_le_right t.d (Date.daysInMonth (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1))
    omega

/-- A duration of at most 24 months always satisfies the cap of art. 45 n.º 2. -/
theorem duracao_ate_dois_anos (d : Date) (meses : Nat) (h : meses ≤ 24) :
    duracaoSancaoValida d meses = true := by
  unfold duracaoSancaoValida
  simp only [decide_eq_true_eq]
  exact addMonths_mono d h

/-! ## Annex II art. 48 and annex III art. 14 n.º 2 b) — proceeds of fines -/

/-- Source: DL 69/2011 [anexo2] art. 48 (vigor 1900-01-01). Proceeds of a fine for an offence against the diploma:
60 % to the State (first component), 40 % to the InCI (second), in units of 10⁻⁵ cent. -/
def repartoCoimas (total : Cents) : Int × Int := (Law.scaled total 60000, Law.scaled total 40000)

/-- Source: DL 69/2011 [anexo3] art. 14 n.º 2 b) (vigor 1900-01-01). The InCI's own revenue from a fine: 40 % of the
fines it applies, even when collected in court or confirmed in whole or part by a court; the rest goes to the State. -/
def receitaPropriaInCI (aplicadaPeloInCI : Bool) (total : Cents) : Int :=
  if aplicadaPeloInCI then Law.scaled total 40000 else 0

/-- The two shares always add up to the whole fine (in units of 10⁻⁵ cent). -/
theorem coimas_soma (total : Cents) :
    (repartoCoimas total).1 + (repartoCoimas total).2 = total * 100000 := by
  unfold repartoCoimas Law.scaled; omega

/-- Annex II art. 48 and annex III art. 14 n.º 2 b) give the InCI the same amount for a fine it applied. -/
theorem coimas_repartos_coincidem (total : Cents) :
    receitaPropriaInCI true total = (repartoCoimas total).2 := rfl

/-! ## Annex II art. 50 — special mentions -/

/-- Source: DL 69/2011 [anexo2] art. 50 n.º 1 (vigor 1900-01-01). A deed or private document on real estate is
complete only if it says whether a mediator took part (with company name and licence number if so) and carries the
warning of the penal consequences of n.º 2. -/
def mencoesCompletas (houveMediador : Bool) (mencionaSeHouveMediador denominacao licenca advertencia : Bool) : Bool :=
  mencionaSeHouveMediador && advertencia && (!houveMediador || (denominacao && licenca))

/-- Source: DL 69/2011 [anexo2] art. 50 n.º 2 (vigor 1900-01-01). A party who, after the warning and before the notary
(or the official replacing him), refuses to give, omits or falsifies the information incurs the penalty for false
testimony or declaration. -/
def incorrePenaFalsidade (advertido perante : Bool) (recusa omite falseia : Bool) : Bool :=
  advertido && perante && (recusa || omite || falseia)

/-- Source: DL 69/2011 [anexo2] art. 50 n.º 3 (vigor 1900-01-01). The notary must send copies of the deeds to the InCI
when there are indications that an unlicensed person took part in the mediation. -/
def deveEnviarCopias (indiciosDeMediadorSemLicenca : Bool) : Bool := indiciosDeMediadorSemLicenca

/-- Source: DL 69/2011 [anexo2] art. 50 n.º 3 (vigor 1900-01-01). The copies are sent in time when sent on or before
the 15th day of the month. -/
def envioTempestivo (envio : Date) : Bool := envio.d ≤ 15

/-! ## Annex II art. 52 — publication -/

/-- Source: DL 69/2011 [anexo2] art. 52 n.º 3 (vigor 1900-01-01). What is published on the InCI website: final
administrative sanctions and precautionary measures, suspended and cancelled licences, cancelled registrations. -/
inductive ActoPublicavel
  | sancaoContraOrdenacional (definitiva : Bool)
  | medidaCautelar (definitiva : Bool)
  | licencaSuspensa
  | licencaCancelada
  | inscricaoCancelada

/-- Source: DL 69/2011 [anexo2] art. 52 n.º 3 (vigor 1900-01-01). Sanctions and measures only by final decision. -/
def publicavel : ActoPublicavel → Bool
  | .sancaoContraOrdenacional d => d
  | .medidaCautelar d => d
  | .licencaSuspensa => true
  | .licencaCancelada => true
  | .inscricaoCancelada => true

/-- The three kinds of publication whose duration art. 52 n.º 4 regulates. -/
inductive Publicitada
  /-- a) main sanction: the date of finality or of res judicata. -/
  | sancaoPrincipal (definitividade : Date)
  /-- b) accessory sanction: date of the final decision and duration in months. -/
  | sancaoAcessoria (decisaoDefinitiva : Date) (meses : Nat)
  /-- c) precautionary measure: last day of its term and date of lifting or revocation, if any. -/
  | medidaCautelar (fimPrazo : Date) (levantamentoOuRevogacao : Option Date)

/-- Source: DL 69/2011 [anexo2] art. 52 n.º 4 a), b), c) (vigor 1900-01-01). Last day the publication must be kept:
two years from finality (main sanction), the end of the sanction (accessory), the earlier of the end of the term and
the lifting or revocation (measure). -/
def fimPublicacao : Publicitada → Date
  | .sancaoPrincipal d => addMonths d 24
  | .sancaoAcessoria d m => fimSancao d m
  | .medidaCautelar fim none => fim
  | .medidaCautelar fim (some l) => if l < fim then l else fim

/-- Source: DL 69/2011 [anexo2] art. 52 n.º 4 (vigor 1900-01-01). The publication must still be kept on `hoje`. -/
def mantemPublicacao (p : Publicitada) (hoje : Date) : Bool := hoje ≤ fimPublicacao p

/-- Art. 52 n.º 4 b) with art. 45 n.º 2: an accessory sanction within the two-year cap is never published longer than
a main sanction decided on the same day. -/
theorem publicacao_acessoria_nao_excede_principal (d : Date) (meses : Nat) (h : meses ≤ 24) :
    (fimPublicacao (.sancaoAcessoria d meses)).key ≤ (fimPublicacao (.sancaoPrincipal d)).key :=
  addMonths_mono d h

/-- A lifted measure is not published beyond its term nor beyond the lifting. -/
theorem medida_levantada_nao_excede (fim l : Date) :
    (fimPublicacao (.medidaCautelar fim (some l))).key ≤ fim.key ∧
    (fimPublicacao (.medidaCautelar fim (some l))).key ≤ l.key := by
  unfold fimPublicacao
  by_cases h : l < fim
  · simp only [h, if_true]
    exact ⟨Nat.le_of_lt h, Nat.le_refl _⟩
  · simp only [h, if_false]
    exact ⟨Nat.le_refl _, Nat.le_of_not_lt h⟩

/-! ## Annex II art. 55 — bond -/

/-- Source: DL 69/2011 [anexo2] art. 58 (vigor 1900-01-01). The diploma enters into force 30 days after publication. -/
def entradaEmVigor (publicacao : Date) : Date := Date.addDays publicacao 30

/-- Source: DL 69/2011 [anexo2] art. 55 n.º 1 a) (vigor 1900-01-01). Last day of the one-year wait: one year from the
earlier of the entry into force and the cessation of activity (if any). -/
def fimEsperaCaucao (publicacao : Date) (cessacao : Option Date) : Date :=
  let ev := entradaEmVigor publicacao
  match cessacao with
  | none => addMonths ev 12
  | some c => addMonths (if c < ev then c else ev) 12

/-- Source: DL 69/2011 [anexo2] art. 55 n.º 1 (vigor 1900-01-01). The bond under DL 77/99 is returned on the
company's request once both conditions hold on `hoje`: a) the year has elapsed, b) every pending call-on-bond
process (pending at the end of that year) has been concluded. -/
def caucaoDevolvivel (requerida : Bool) (publicacao : Date) (cessacao : Option Date) (hoje : Date)
    (todosProcessosConcluidos : Bool) : Bool :=
  requerida && fimEsperaCaucao publicacao cessacao < hoje && todosProcessosConcluidos

/-- Source: DL 69/2011 [anexo2] art. 55 n.º 2 (vigor 1900-01-01). Until the bond is returned the InCI decides on
calling it, on the request of the interested parties. -/
def inciDecideAccionamento (caucaoJaDevolvida requerimentoDeInteressado : Bool) : Bool :=
  !caucaoJaDevolvida && requerimentoDeInteressado

/-- Source: DL 69/2011 [anexo2] art. 55 n.º 3 (vigor 1900-01-01). Only facts occurring up to the entry into force of
the diploma count for calling the bond. -/
def factoRelevanteParaAccionamento (publicacao facto : Date) : Bool := facto ≤ entradaEmVigor publicacao

/-- Source: DL 69/2011 [anexo2] art. 55 n.º 4 (vigor 1900-01-01). The obligation to provide a bond is extinguished. -/
def obrigacaoDeCaucao : Bool := false

/-! ## Annex III art. 5 — conselho directivo -/

/-- Source: DL 69/2011 [anexo3] art. 5 n.º 2 (vigor 1900-01-01). One president and two members (vogais). -/
def composicaoCDValida (presidentes vogais : Nat) : Bool := presidentes == 1 && vogais == 2

/-- Source: DL 69/2011 [anexo3] art. 5 n.º 3 (vigor 1900-01-01). A vogal may act as vice-president on the president's
proposal and by order of the minister. -/
def podeSerVicePresidente (eVogal propostaDoPresidente despachoDoMinistro : Bool) : Bool :=
  eVogal && propostaDoPresidente && despachoDoMinistro

/-- Source: DL 69/2011 [anexo3] art. 5 n.º 5 (vigor 1900-01-01). The council is bound to meet in extraordinary session
when convened by the president, on his own initiative or at the request of the majority of its three members
(`solicitantes` of 3). -/
def reuniaoExtraordinariaConvocavel (convocadaPeloPresidente : Bool) (solicitantes : Nat) : Bool :=
  convocadaPeloPresidente || 2 * solicitantes > 3

/-- Source: DL 69/2011 [anexo3] art. 5 n.º 8 (vigor 1900-01-01). The president (or his substitute) may take any act of
the council for duly grounded urgency; the act is regular only if ratified at the next ordinary meeting. -/
def atoUrgenteRegular (urgenciaFundamentada ratificadoNaPrimeiraOrdinaria : Bool) : Bool :=
  urgenciaFundamentada && ratificadoNaPrimeiraOrdinaria

/-! ## Annex III art. 6 — conselho consultivo -/

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 8 (vigor 1900-01-01). At most four ordinary meetings a year. -/
def reunioesOrdinariasValidas (reunioesNoAno : Nat) : Bool := reunioesNoAno ≤ 4

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 8 (vigor 1900-01-01). An extraordinary meeting may be requested by at least
one third of the members, or by the conselho directivo. -/
def reuniaoExtraordinariaPedida (pedidoPeloCD : Bool) (membros pedem : Nat) : Bool :=
  pedidoPeloCD || 3 * pedem ≥ membros

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 9 (vigor 1900-01-01). Quorum: at least half of the members present,
including the president or, in his absence, his substitute. `base` is the headcount taken as "membros". -/
def quorum (base presentes : Nat) (presidenteOuSuplentePresente : Bool) : Bool :=
  2 * presentes ≥ base && presidenteOuSuplentePresente

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 9 (vigor 1900-01-01). Deliberation by majority of votes (more in favour than
against), valid only with quorum. -/
def deliberacaoValida (base presentes : Nat) (presidenteOuSuplente : Bool) (favor contra : Nat) : Bool :=
  quorum base presentes presidenteOuSuplente && favor > contra

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 6 (vigor 1900-01-01). A nominated member's three-year mandate ends on the
corresponding day of the 36th month after appointment (it is renewable). -/
def fimMandatoConsultivo (nomeacao : Date) : Date := addMonths nomeacao 36

/-- Source: DL 69/2011 [anexo3] art. 6 n.º 5 (vigor 1900-01-01). Members under alíneas l) to o) are appointed by order
of the minister on proposal of the entities represented. -/
def designacaoValida (despachoMinistro propostaDaEntidade : Bool) : Bool := despachoMinistro && propostaDaEntidade

/-- Two readings of "metade dos seus membros" in art. 6 n.º 9 differ: with 12 voting and 3 non-voting members, 6
present (all voting) is a quorum if the base is the 12 voting members but not if it is all 15. -/
theorem quorum_leituras :
    quorum 12 6 true = true ∧ quorum 15 6 true = false := by decide

/-- A tie never produces a deliberation (no one has a casting vote in the text). -/
theorem empate_nao_aprova (base presentes : Nat) (p : Bool) (v : Nat) :
    deliberacaoValida base presentes p v v = false := by
  simp [deliberacaoValida]

/-- Without the president (or substitute) there is no quorum, whatever the attendance. -/
theorem sem_presidente_sem_quorum (base presentes : Nat) : quorum base presentes false = false := by
  simp [quorum]

/-! ## Annex III art. 8 — technical commissions -/

/-- Source: DL 69/2011 [anexo3] art. 8 n.º 4 (vigor 1900-01-01). Members and substitutes are appointed for two years,
on proposal of the entities represented, by order of the minister. -/
def fimMandatoComissao (designacao : Date) : Date := addMonths designacao 24

/-- Source: DL 69/2011 [anexo3] art. 8 n.º 8 (vigor 1900-01-01). Quorum: at least half of the members, necessarily
including the president or substitute (who presides without a vote); majority of votes decides. -/
def deliberacaoComissaoValida (base presentes : Nat) (presidenteOuSubstituto : Bool) (favor contra : Nat) : Bool :=
  quorum base presentes presidenteOuSubstituto && favor > contra

/-! ## Annex III art. 25 — option of the former civil servants -/

/-- Source: DL 69/2011 [anexo3] art. 25 n.º 1 (vigor 1900-01-01). The 90-day option period starts at the notification
or, where there are no selection methods, at the publication of the lists; last day = start + 90. -/
def fimPrazoOpcao (haMetodosDeSelecao : Bool) (notificacao publicacaoListas : Date) : Date :=
  Date.addDays (if haMetodosDeSelecao then notificacao else publicacaoListas) 90

/-- Source: DL 69/2011 [anexo3] art. 25 n.º 1 and 2 (vigor 1900-01-01). A valid option: written, individual,
irrevocable, addressed to the president of the conselho directivo and made within the period. -/
def opcaoValida (escrita individual irrevogavel dirigidaAoPresidente : Bool) (haMetodos : Bool)
    (notificacao publicacaoListas entrega : Date) : Bool :=
  escrita && individual && irrevogavel && dirigidaAoPresidente &&
    entrega ≤ fimPrazoOpcao haMetodos notificacao publicacaoListas

/-- Source: DL 69/2011 [anexo3] art. 25 n.º 3 (vigor 1900-01-01). The employment contract releases the former post;
the end of the civil-service tie takes effect on publication in the 2.ª série of the Diário da República. -/
def fimVinculoFuncaoPublica (contratoCelebrado : Bool) (publicacaoDR : Date) : Option Date :=
  if contratoCelebrado then some publicacaoDR else none

/-- Source: DL 69/2011 [anexo3] art. 25 n.º 4 (vigor 1900-01-01). Posts of the transitional corps are extinguished as
they fall vacant. -/
def lugarExtinto (vagou : Bool) : Bool := vagou

end Law.Acts.DL_69_2011.P003
