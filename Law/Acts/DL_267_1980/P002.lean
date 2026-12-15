import Law.Common

/-!
# DL 267/1980 (eleições para a Assembleia Legislativa Regional dos Açores), batch 002

## Articles formalized
67 (propaganda gráfica e sonora), 70 (custo da utilização), 74 (telefone), 75 (arrendamento), 77-A (voto antecipado em
mobilidade), 80 (voto antecipado de doentes e presos), 81 (voto antecipado no estrangeiro), 84 (segredo do voto),
91 (continuidade e encerramento da votação), 94 (proibição de propaganda), 95 (não eleitores), 97 (boletins de voto),
101 (reclamações), 108 (envio ao apuramento geral), 109, 110, 111 (assembleia de apuramento geral), 114 (termo do
apuramento), 116 (acta), 118 (mapa nacional), 121 (recurso para o Tribunal Constitucional), 159-B, 159-C
(divulgação de listas sem paridade), 160 (certidões).

## Modelling choices and readings
* `diasAntes` = number of days before election day; `diasApos` / `horasApos` = elapsed time since the trigger. "Até ao
  N.º dia anterior" is read as inclusive (`N ≤ diasAntes`); "entre o X.º e o Y.º dias anteriores" as `Y ≤ diasAntes ≤ X`.
  "No prazo de N horas/dias" is `≤ N`. Times of day are minutes after midnight (19 horas = 1140).
* Art. 67 n.º 2 "tantos quantas": equality of the number of spaces and the number of lists.
* Art. 70 n.º 4: "receita líquida correspondente a um quarto da lotação" is `lotacao * receitaLiquidaPorLugar / 4`, kept
  as `4 * preco ≤ lotacao * receita` so no rounding is invented. `receitaLiquidaPorLugar` is a parameter.
* Art. 70 n.º 3 and art. 110 n.º 1: "voto de qualidade" is `votoQualidade`: the president's side wins a tie.
* Art. 97 n.º 8: "mais 10 %" has no rounding rule; `boletinsMinimos` takes the ceiling and is read as a minimum.
  `boletins_exatos_impossiveis` shows that an exact count is impossible when 10 does not divide the number of voters.
* Art. 101 n.º 4: absolute majority is of the members present (`2 * votos > presentes`). The
  president decides only on a tie ("tendo o presidente voto de desempate"), i.e. when
  `favor = contra` and neither side has an absolute majority. With no absolute majority and no
  tie (abstentions) no deliberation is taken: `deliberacaoMesa` is `false`. The text does not
  say what happens then; CPA (DL 4/2015) art. 32 n.º 2 treats that case separately (new vote,
  then adjournment), and that is not encoded.
* Art. 116 n.º 2: "dois exemplares ... à CNE e ao membro do Governo" is read as two copies to each addressee.
* Art. 118: the base of the percentage is not stated; `percentagemMilli` takes it as a parameter, floored.
* Art. 95 n.º 4: "só podem ser transmitidas após o encerramento das assembleias ou secções de voto" is read as the
  closure of the assembleia or secção where the images were obtained (`encerradaAquela`).
* Art. 77-A: the acts of the services (n.os 6, 7), the secrecy of the ballot (n.º 12) and "forma legível" are not decidable
  conditions and only the checklist of formalities is encoded. Cross-references to arts. 41, 42, 45-A, 62, 65, 77, 79,
  90 are inputs or are only used in the observed remissions.
* Art. 70 n.º 1: "gratuita" is encoded as zero price charged to candidatures for the three kinds of resource; art. 70 n.º 4
  fixes the only exception, the price of the sala.

## Findings
None.

## Observed, not counted as findings (wrong cross-references in the DB's consolidated text)
The consolidated text of DL 267/1980 in the DB has the remissions below. They are not findings: the
republication annexed to Lei Orgânica n.º 3/2026 (art. 4: "com a redação introduzida pela presente
lei e as necessárias correções materiais"; in force 2026-09-11, art. 5) already cites the right
article, so the errors exist only in the consolidated text, which the DRE has not updated. The
numbers coincide with those of Lei 14/1979 (there 62 n.º 2, 65 n.º 1, 41 and 90 n.º 3 are the right
targets); this is an inference about where they come from, not something the DB states. The theorems
prove what the consolidated text says.
* `art70_n2_remissao_62`: art. 70 n.º 2 has "emissões previstas no n.º 2 do artigo 62.º"; art. 62 is
  the definition of propaganda, with one unnumbered paragraph. Target: art. 63 n.º 2 (tempos de
  antena). Republication: "emissões previstas no n.º 2 do artigo 63.º".
* `art70_n4_remissao_65`: art. 70 n.º 4 has "a declaração prevista no n.º 1 do artigo 65.º"; art. 65
  n.º 1 is the newspapers' communication to the CNE. Target: art. 66 n.º 1 (declaration by the
  owners of salas). Republication: "a declaração prevista no n.º 1 do artigo 66.º".
* `art80_n8_remissao_41`: art. 80 n.º 8 has "até à hora prevista no artigo 41.º"; art. 41
  (assembleia de voto, desdobramentos) fixes no hour. Target: art. 42 ("às 8 horas da manhã"), which
  art. 77-A n.º 18 cites. Republication: "até à hora prevista no artigo 42.º".
* `art114_n2_remissao_90_n3`: art. 114 n.º 2 has "nos termos do n.º 3 do artigo 90.º"; art. 90 has
  only n.os 1 and 2 (order of voting). Target: art. 92 n.º 3 ("O reconhecimento da impossibilidade
  definitiva da realização da votação ou o seu adiamento competem ao membro do Governo Regional").
  Republication: "nos termos do n.º 3 do artigo 92.º".
* Not formalised: art. 97 n.º 3 has "sorteio efectuado nos termos do artigo 31.º" (31 is
  "Reclamações"; the draw is art. 32; republication: "artigo 32.º"). Art. 80 n.º 3 has "n.º 3 do
  artigo 79.º", a repealed article (republication: "n.º 3 do artigo 77.º").

## Republication differs from the consolidated text (art. 110)
The republication of Lei Orgânica n.º 3/2026 says, in art. 110 n.º 1 a) and e), "círculo judicial de
Angra do Heroísmo" and "secretário de justiça"; the consolidated text in the DB says "Círculo
Judicial de Ponta Delgada" and "secretário judicial". This module follows the consolidated text.

## Left out
Art. 77-A n.os 6, 7, 9, 12 (services' duties, ballot secrecy), art. 97 n.º 9 ("sempre que possível", coordination with
associations), n.º 8 estimate of visually impaired voters ("sempre que possível"), art. 110 n.º 1 designation by the
members of the Government (who appoints, no condition), art. 111 n.º 1 and n.º 3 only as acceptance of sources.
-/

namespace Law.Acts.DL_267_1980.P002

open Law

/-! ### Shared helpers -/

/-- Casting ("de qualidade" or "de desempate") vote of the president: the side with more votes wins; on a tie the side
the president voted for wins. -/
def votoQualidade (favor contra : Nat) (presidenteFavor : Bool) : Bool :=
  decide (contra < favor) || (favor == contra && presidenteFavor)

/-- Within a reserved zone around the assembleia de voto: inside it or at most 500 m away (arts. 84 n.º 2, 94 n.º 1,
95 n.º 3 c)). -/
def naZonaReservada (dentroAssembleia : Bool) (distanciaMetros : Nat) : Bool :=
  dentroAssembleia || decide (distanciaMetros ≤ 500)

/-- 19 horas, in minutes after midnight (art. 91). -/
def horaEncerramento : Nat := 19 * 60

/-! ### Art. 67 -/

/-- Source: DL 267/1980 [decreto] art. 67 n.º 1 (vigor 2000-07-15). The juntas de freguesia must set up the special
posting spaces at least three days before the start of the campaign. -/
def espacosEstabelecidosEmTempo (diasAntesCampanha : Nat) : Bool := decide (3 ≤ diasAntesCampanha)

/-- Source: DL 267/1980 [decreto] art. 67 n.º 2 (vigor 2000-07-15). The spaces must be as many as the lists presented
for the círculo. -/
def espacosConformes (espacos listasNoCirculo : Nat) : Bool := espacos == listasNoCirculo

/-- Kinds of electoral propaganda in art. 67 n.º 3 and n.º 4. -/
inductive TipoPropaganda
  | cartaz
  | sonora
  | inscricaoOuPinturaMural
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 67 n.º 3 (vigor 2000-07-15). Posting posters and sound propaganda need neither
authorisation nor communication to the administrative authorities (`some false`); the text says
nothing about inscriptions or murals (`none`). -/
def propagandaRequerAutorizacao : TipoPropaganda → Option Bool
  | .cartaz | .sonora => some false
  | .inscricaoOuPinturaMural => none

/-- Place where propaganda is attempted (art. 67 n.º 4). -/
structure LocalPropaganda where
  monumentoNacional : Bool
  edificioReligioso : Bool
  sedeOrgaoSoberania : Bool
  sedeRegiaoAutonoma : Bool
  sedePoderLocal : Bool
  sinalTransito : Bool
  /-- inside any repartição or public building -/
  interiorRepartiçãoOuEdificioPublico : Bool
  /-- inside any building open to the public, including commercial establishments -/
  interiorFranqueadoAoPublico : Bool

/-- Source: DL 267/1980 [decreto] art. 67 n.º 4 (vigor 2000-07-15). Posters and murals (inscriptions or paintings) are
forbidden in national monuments, religious buildings, seats of sovereign bodies, of the autonomous regions or of local
government, traffic signs, and inside public buildings or buildings open to the public. Sound
propaganda is not covered by n.º 4. -/
def afixacaoProibida (t : TipoPropaganda) (l : LocalPropaganda) : Bool :=
  t != .sonora && (l.monumentoNacional || l.edificioReligioso || l.sedeOrgaoSoberania
    || l.sedeRegiaoAutonoma || l.sedePoderLocal || l.sinalTransito
    || l.interiorRepartiçãoOuEdificioPublico || l.interiorFranqueadoAoPublico)

/-! ### Art. 70 -/

/-- Resources whose use is regulated in art. 70. -/
inductive Recurso
  | radioTelevisao
  | publicacaoJornalistica
  | edificioOuRecintoPublico
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 70 n.º 1 (vigor 2006-09-01). Use of radio and television broadcasts, journalistic
publications and public buildings or grounds is free of charge to the candidatures. -/
def custoParaCandidatura (_ : Recurso) : Cents := 0

/-- Source: DL 267/1980 [decreto] art. 70 n.º 2 (vigor 2006-09-01). The Region pays the radio/television stations the
amount of the homologated table for the proven broadcasts (`emissaoPrevista` = the broadcasts the article points to);
nothing otherwise. -/
def compensacaoDevida (emissaoPrevista usoComprovado : Bool) (valorTabela : Cents) : Cents :=
  if emissaoPrevista && usoComprovado then valorTabela else 0

/-- Source: DL 267/1980 [decreto] art. 70 n.º 2 (vigor 2006-09-01). The tables are homologated by the 6th day before the
opening of the campaign at the latest. -/
def tabelaHomologadaEmTempo (diasAntesAbertura : Nat) : Bool := decide (6 ≤ diasAntesAbertura)

/-- Members of the arbitration commission of art. 70 n.º 3. -/
inductive MembroComissao
  | direccaoRegionalOrganizacaoAdministracaoPublica
  | inspecaoAdministrativaRegional
  | televisao
  | estacoesRadio
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 70 n.º 3 (vigor 2006-09-01). The commission has one representative of each of the four
bodies named; the one from the Direcção Regional presides and has the casting vote. -/
def comissaoArbitralConforme (membros : List MembroComissao) : Bool :=
  membros.length == 4
    && membros.contains .direccaoRegionalOrganizacaoAdministracaoPublica
    && membros.contains .inspecaoAdministrativaRegional
    && membros.contains .televisao
    && membros.contains .estacoesRadio

/-- Source: DL 267/1980 [decreto] art. 70 n.º 3 (vigor 2006-09-01). A decision of the commission: majority, with the
president's casting vote on a tie. -/
def decisaoComissaoArbitral (favor contra : Nat) (presidenteFavor : Bool) : Bool :=
  votoQualidade favor contra presidenteFavor

/-- Source: DL 267/1980 [decreto] art. 70 n.º 4 (vigor 2006-09-01). The owner or operator of a sala must indicate the price
when making the declaration or when the sala was requisitioned. -/
def deveIndicarPreco (fezDeclaracao houveRequisicao : Bool) : Bool := fezDeclaracao || houveRequisicao

/-- Source: DL 267/1980 [decreto] art. 70 n.º 4 (vigor 2006-09-01). The price may not exceed the net receipt of a quarter
of the sala's capacity at a normal show: `preco ≤ lotacao * receitaLiquidaPorLugar / 4`. -/
def precoAdmissivel (preco : Cents) (lotacao : Nat) (receitaLiquidaPorLugar : Cents) : Bool :=
  decide (4 * preco ≤ (lotacao : Int) * receitaLiquidaPorLugar)

/-- Source: DL 267/1980 [decreto] art. 70 n.º 5 (vigor 2006-09-01). The price and the other conditions of use are the same
for all candidatures. -/
def condicoesUniformes {α : Type} [BEq α] : List α → Bool
  | [] => true
  | x :: r => r.all (· == x)

/-- The price cap is monotone in the capacity. -/
theorem precoAdmissivel_mono (p : Cents) (l₁ l₂ : Nat) (r : Cents) (hr : 0 ≤ r) (hl : l₁ ≤ l₂)
    (h : precoAdmissivel p l₁ r = true) : precoAdmissivel p l₂ r = true := by
  unfold precoAdmissivel at *
  simp only [decide_eq_true_eq] at *
  have : (l₁ : Int) ≤ l₂ := by exact_mod_cast hl
  exact Int.le_trans h (Int.mul_le_mul_of_nonneg_right this hr)

/-- With four members a tie 2-2 is possible and the casting vote always yields a decision: exactly one of the two sides
(approve / reject) prevails. -/
theorem comissao_decide_sempre (favor contra : Nat) (p : Bool) (h : favor + contra = 4) :
    votoQualidade favor contra p = true ∨ votoQualidade contra favor (!p) = true := by
  unfold votoQualidade
  cases p <;> simp <;> omega

/-! ### Art. 74 -/

/-- Source: DL 267/1980 [decreto] art. 74 n.º 1 (vigor 2000-07-15). A party is entitled to one telephone for each círculo
where it presents candidates. -/
def telefonesDevidos (circulosComCandidatos : Nat) : Nat := circulosComCandidatos

/-- Source: DL 267/1980 [decreto] art. 74 n.º 2 (vigor 2000-07-15). The installation may be requested from the date of the
presentation of the candidacies onwards. -/
def requerimentoTelefoneAdmissivel (apresentacaoCandidaturas requerimento : Date) : Bool :=
  decide (apresentacaoCandidaturas ≤ requerimento)

/-- Source: DL 267/1980 [decreto] art. 74 n.º 2 (vigor 2000-07-15). The installation must be done within eight days of the
request. -/
def instalacaoTelefoneTempestiva (requerimento instalacao : Date) : Bool :=
  decide (instalacao ≤ requerimento.addDays 8)

/-! ### Art. 75 -/

/-- Source: DL 267/1980 [decreto] art. 75 n.º 1 (vigor 2000-07-15). Period in which a tenant of an urban property may devote
it to the campaign: from the publication of the decree setting the election day to twenty days after the election. -/
def periodoArrendamentoCampanha (publicacaoDecreto eleicao dia : Date) : Bool :=
  decide (publicacaoDecreto ≤ dia) && decide (dia ≤ eleicao.addDays 20)

/-- Source: DL 267/1980 [decreto] art. 75 n.º 1 (vigor 2000-07-15). The tenant may devote the property to the preparation and
running of the campaign, through parties or coalitions, whatever the purpose of the lease and notwithstanding any contrary
clause; a sublease may not be for more than the rent. -/
def cedenciaParaCampanhaPermitida (publicacaoDecreto eleicao dia : Date) (atravesPartidoOuColigacao fimCampanha
    : Bool) (eSublocacao : Bool) (valorSublocacao renda : Cents) : Bool :=
  periodoArrendamentoCampanha publicacaoDecreto eleicao dia && atravesPartidoOuColigacao && fimCampanha
    && (!eSublocacao || decide (valorSublocacao ≤ renda))

/-- Parties jointly liable under art. 75 n.º 2. -/
inductive Responsavel
  | arrendatario
  | candidato
  | partidoPolitico
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 75 n.º 2 (vigor 2000-07-15). Tenants, candidates and parties are jointly and severally
liable for all damage caused by the use. -/
def responsaveisSolidarios (usoDoArt75 : Bool) : List Responsavel :=
  if usoDoArt75 then [.arrendatario, .candidato, .partidoPolitico] else []

/-- Source: DL 267/1980 [decreto] art. 75 n.º 2 (vigor 2000-07-15). Each jointly liable party can be asked for the whole
damage. -/
def exigivelA (usoDoArt75 : Bool) (r : Responsavel) (dano : Cents) : Cents :=
  if r ∈ responsaveisSolidarios usoDoArt75 then dano else 0

theorem exigivel_todo_o_dano (r : Responsavel) (d : Cents) : exigivelA true r d = d := by
  cases r <;> simp [exigivelA, responsaveisSolidarios]

/-! ### Art. 77-A -/

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 1 (vigor 1900-01-01). Any elector registered in the Região Autónoma dos
Açores who wishes to may vote early in mobility. -/
def podeVotarAntecipadoMobilidade (recenseadoNosAcores querVotar : Bool) : Bool :=
  recenseadoNosAcores && querVotar

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 3 (vigor 1900-01-01). The intention must be declared between the 14th and the
10th day before the election. -/
def manifestacaoMobilidadeTempestiva (diasAntes : Nat) : Bool := decide (10 ≤ diasAntes ∧ diasAntes ≤ 14)

/-- Content of the manifestation of intention (art. 77-A n.º 4). -/
structure ManifestacaoMobilidade where
  nomeCompleto : Bool
  dataNascimento : Bool
  numeroIdentificacaoCivil : Bool
  morada : Bool
  mesaEscolhida : Bool
  correioEletronico : Bool
  contactoTelefonico : Bool

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 4 (vigor 1900-01-01). The manifestation must contain items a) to e) and an
e-mail address or a telephone contact (item f). -/
def manifestacaoCompleta (m : ManifestacaoMobilidade) : Bool :=
  m.nomeCompleto && m.dataNascimento && m.numeroIdentificacaoCivil && m.morada && m.mesaEscolhida
    && (m.correioEletronico || m.contactoTelefonico)

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 5 (vigor 1900-01-01). When the data are inconsistent the elector is contacted
within 24 hours. -/
def contactoDesconformidadeTempestivo (horas : Nat) : Bool := decide (horas ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 8 (vigor 1900-01-01). Voting takes place on the 7th day before the election,
the elector showing the identity document and stating círculo and freguesia. -/
def admitidoAVotarMobilidade (diasAntes : Nat) (identificado indicouCirculoEFreguesia : Bool) : Bool :=
  diasAntes == 7 && identificado && indicouCirculoEFreguesia

/-- Colours of the envelopes in art. 77-A n.º 10. -/
inductive CorSobrescrito
  | branco
  | azul
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 10 (vigor 1900-01-01). The president hands over the ballot of the elector's
círculo and two envelopes, one white and one blue. -/
def sobrescritosEntregues : List CorSobrescrito := [.branco, .azul]

/-- State of the ballot and the envelopes after the elector has voted (art. 77-A n.os 11 to 14). -/
structure EstadoVoto where
  dobradoEmQuatro : Bool
  brancoFechado : Bool
  brancoDentroDoAzul : Bool
  azulFechado : Bool
  azulComNomeNicCirculoFreguesia : Bool
  azulSeladoComVinheta : Bool
  duplicadoVinhetaEntregue : Bool

/-- Source: DL 267/1980 [decreto] art. 77-A n.os 11 a 14 (vigor 1900-01-01). The ballot is folded in four inside the closed
white envelope, which goes inside the closed blue envelope; the blue envelope shows name, civil identification number,
círculo and freguesia and is sealed with the security seal, the duplicate of which is handed to the elector as proof. -/
def votoMobilidadeRegular (e : EstadoVoto) : Bool :=
  e.dobradoEmQuatro && e.brancoFechado && e.brancoDentroDoAzul && e.azulFechado
    && e.azulComNomeNicCirculoFreguesia && e.azulSeladoComVinheta && e.duplicadoVinhetaEntregue

/-- One elector's entry in the acta (art. 77-A n.º 16). -/
structure RegistoNaAta where
  nome : Bool
  numeroIdentificacaoCivil : Bool
  circulo : Bool
  freguesia : Bool

/-- Source: DL 267/1980 [decreto] art. 77-A n.os 15 e 16 (vigor 1900-01-01). The acta, sent to the president of the
assembleia de apuramento geral, must give the number of early voters per círculo and, for each, name, civil identification
number, círculo and freguesia (plus any occurrences). -/
def ataMobilidadeCompleta (numeroPorCirculoIndicado : Bool) (registos : List RegistoNaAta) : Bool :=
  numeroPorCirculoIndicado
    && registos.all (fun r => r.nome && r.numeroIdentificacaoCivil && r.circulo && r.freguesia)

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 17 (vigor 1900-01-01). The security forces collect the material on the day
after the early vote. -/
def recolhaMobilidadeTempestiva (diasAposVoto : Nat) : Bool := diasAposVoto == 1

/-- Source: DL 267/1980 [decreto] art. 77-A n.º 18 (vigor 1900-01-01). The junta de freguesia must deliver the votes by the
day and hour fixed in art. 42 (`limite`, minutes counted from a common origin). -/
def entregaJuntaMobilidadeTempestiva (momentoEntrega limite : Nat) : Bool := decide (momentoEntrega ≤ limite)

/-- The collection of material (day after) falls on the 6th day before the election, inside the days before the vote
(n.º 8: 7th day) and the manifestation window (n.º 3: 14th to 10th) already closed. -/
theorem mobilidade_cronologia :
    manifestacaoMobilidadeTempestiva 10 = true ∧ manifestacaoMobilidadeTempestiva 9 = false ∧
    admitidoAVotarMobilidade 7 true true = true ∧ (7 - 1 = 6) := by decide

/-! ### Art. 80 -/

/-- Reason for early voting under art. 80 (art. 77 n.º 1 e) and f)). -/
inductive MotivoVotoAntecipado
  | doenteInternado
  | preso
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 80 n.º 1 (vigor 2020-08-22). The request is addressed to the president of the câmara of
the municipality of registration up to the 20th day before the election, stating the civil identification number and
attaching proof: the attending doctor's certificate confirmed by the hospital management (doente) or the certificate
of the prison director (preso). -/
def requerimentoVotoAntecipadoValido (m : MotivoVotoAntecipado) (diasAntes : Nat) (indicouNic : Bool)
    (atestadoMedico confirmadoPelaDireccaoHospital emitidoPeloDiretorPrisional : Bool) : Bool :=
  decide (20 ≤ diasAntes) && indicouNic &&
    match m with
    | .doenteInternado => atestadoMedico && confirmadoPelaDireccaoHospital
    | .preso => emitidoPeloDiretorPrisional

/-- Source: DL 267/1980 [decreto] art. 80 n.º 2 (vigor 2020-08-22). The president sends the documentation by registered mail with
acknowledgement of receipt up to the 17th day before the election. -/
def envioDocumentacaoTempestivo (diasAntes : Nat) (correioRegistadoComAviso : Bool) : Bool :=
  decide (17 ≤ diasAntes) && correioRegistadoComAviso

/-- Source: DL 267/1980 [decreto] art. 80 n.º 3 (vigor 2020-08-22). The lists are notified by the 16th day before the election. -/
def notificacaoListasTempestiva (diasAntes : Nat) : Bool := decide (16 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 80 n.º 4 (vigor 2020-08-22). The list delegates are named by the 14th day before the
election. -/
def nomeacaoDelegadosTempestiva (diasAntes : Nat) : Bool := decide (14 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 80 n.º 5 (vigor 2020-08-22). The president visits the establishment between the 13th
and the 10th day before the election, on a day and hour announced to the director and the delegates. -/
def diligenciaEstabelecimentoTempestiva (diasAntes : Nat) (anunciadaAoDiretorEDelegados : Bool) : Bool :=
  decide (10 ≤ diasAntes ∧ diasAntes ≤ 13) && anunciadaAoDiretorEDelegados

/-- Source: DL 267/1980 [decreto] art. 80 n.º 6 (vigor 2020-08-22). The president may exceptionally be replaced by any
accredited vereador. -/
def substituicaoPresidenteValida (excecional vereadorDoMunicipio credenciado : Bool) : Bool :=
  excecional && vereadorDoMunicipio && credenciado

/-- Source: DL 267/1980 [decreto] art. 80 n.º 7 (vigor 2020-08-22). The blue envelope is sent by post to the mesa, care of the
junta de freguesia, by the 7th day before the election. -/
def envioSobrescritoAzulTempestivo (diasAntes : Nat) : Bool := decide (7 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 80 n.º 8 (vigor 2020-08-22). The junta delivers the votes to the president of the mesa
by the hour referred to (`limite`; see `art80_n8_remissao_41`). -/
def entregaJuntaTempestiva (momentoEntrega limite : Nat) : Bool := decide (momentoEntrega ≤ limite)

/-- The deadlines of art. 80 are in strictly decreasing order of days before the election, so the steps are sequential:
request (20), dispatch (17), notification (16), delegates (14), visit (13 to 10), posting of the blue envelope (7). -/
theorem prazos_art80_ordenados :
    [20, 17, 16, 14, 13, 10, 7].Pairwise (· > ·) := by decide

/-- A request filed after the 20th day before the election (here the 19th) is rejected, for both
motives. -/
theorem requerimento_20_dias (m : MotivoVotoAntecipado) :
    requerimentoVotoAntecipadoValido m 19 true true true true = false := by
  cases m <;> rfl

/-! ### Art. 81 -/

/-- Source: DL 267/1980 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Electors abroad (art. 77 n.º 2) vote between the 12th and the
10th day before the election. -/
def votoEstrangeiroTempestivo (diasAntes : Nat) : Bool := decide (10 ≤ diasAntes ∧ diasAntes ≤ 12)

/-- Source: DL 267/1980 [decreto] art. 81 n.º 2 (vigor 1900-01-01). For electors of art. 77 n.º 2 a) and b), the Ministry of
Foreign Affairs designates a diplomatic official to collect the electoral mail when it recognises they cannot travel. -/
def designaFuncionarioDiplomatico (alineaAOuB : Bool) (impossibilidadeDeDeslocacao : Bool) : Bool :=
  alineaAOuB && impossibilidadeDeDeslocacao

/-- Source: DL 267/1980 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Lists can oversee these operations if they name delegates by
the 16th day before the election. -/
def fiscalizacaoPelasListas (diasAntesNomeacao : Nat) : Bool := decide (16 ≤ diasAntesNomeacao)

/-- The window abroad (12 to 10) lies inside the window for the ones in the Region of art. 80 n.º 5 (13 to 10): the last day
is the same. -/
theorem janela_estrangeiro_dentro_art80 (d : Nat) :
    votoEstrangeiroTempestivo d = true → diligenciaEstabelecimentoTempestiva d true = true := by
  unfold votoEstrangeiroTempestivo diligenciaEstabelecimentoTempestiva
  simp only [decide_eq_true_eq, Bool.and_true]
  omega

/-! ### Art. 84 -/

/-- Source: DL 267/1980 [decreto] art. 84 n.º 1 (vigor 1900-01-01). No one may be obliged to reveal their vote; no authority may
ask about it, except for statistical data that cannot identify the voter. -/
def perguntaSobreVotoPermitida (porAutoridade dadosEstatisticosNaoIdentificaveis : Bool) : Bool :=
  !porAutoridade || dadosEstatisticosNaoIdentificaveis

/-- Source: DL 267/1980 [decreto] art. 84 n.º 1 (vigor 1900-01-01). Nobody can be obliged, whatever the pretext, to reveal
their vote. -/
def podeSerObrigadoARevelar (_pretexto : Bool) : Bool := false

/-- Source: DL 267/1980 [decreto] art. 84 n.º 2 (vigor 1900-01-01). Inside the assembleia de voto and up to 500 m outside,
nobody may reveal which list they will vote or have voted for. -/
def revelarListaProibido (dentroAssembleia : Bool) (distanciaMetros : Nat) : Bool :=
  naZonaReservada dentroAssembleia distanciaMetros

/-! ### Art. 91 -/

/-- Source: DL 267/1980 [decreto] art. 91 n.º 1 (vigor 2006-09-01). The assembly works without interruption until voting and
counting are concluded: it may not be suspended. -/
def podeInterromper (_ : Bool) : Bool := false

/-- Source: DL 267/1980 [decreto] art. 91 n.º 2 (vigor 2006-09-01). Electors are admitted into the assembleia until 19 horas. -/
def podeEntrar (minuto : Nat) : Bool := decide (minuto ≤ horaEncerramento)

/-- Source: DL 267/1980 [decreto] art. 91 n.º 2 (vigor 2006-09-01). After 19 horas only the electors present may vote. -/
def podeVotarAs (minuto : Nat) (jaPresenteNaAssembleia : Bool) : Bool :=
  decide (minuto ≤ horaEncerramento) || jaPresenteNaAssembleia

/-- Source: DL 267/1980 [decreto] art. 91 n.º 3 (vigor 2006-09-01). The president closes the voting when all registered electors
have voted or, after 19 horas, when all present electors have voted. -/
def votacaoEncerravel (minuto : Nat) (todosInscritosVotaram todosPresentesVotaram : Bool) : Bool :=
  todosInscritosVotaram || (decide (horaEncerramento < minuto) && todosPresentesVotaram)

/-- Before or at 19 horas, voting of everyone present is not enough to close if some registered elector has not voted. -/
theorem nao_encerra_ate_19h (m : Nat) (hm : m ≤ horaEncerramento) (p : Bool) :
    votacaoEncerravel m false p = false := by
  unfold votacaoEncerravel
  have : ¬ (horaEncerramento < m) := by omega
  simp [this]

/-! ### Art. 94 -/

/-- Source: DL 267/1980 [decreto] art. 94 n.º 2 (vigor 2006-09-01). Displaying symbols, acronyms, signs, badges or stickers of
any lists is propaganda too. -/
def ePropaganda (actividadeDePropaganda exibeSimbolosOuAutocolantesDeListas : Bool) : Bool :=
  actividadeDePropaganda || exibeSimbolosOuAutocolantesDeListas

/-- Source: DL 267/1980 [decreto] art. 94 n.º 1 (vigor 2006-09-01). Propaganda is forbidden inside the assembleia de voto and
up to 500 m outside. -/
def propagandaProibida (propaganda : Bool) (dentroAssembleia : Bool) (distanciaMetros : Nat) : Bool :=
  propaganda && naZonaReservada dentroAssembleia distanciaMetros

/-- The prohibition zone of art. 94 and the zone where voting preferences may not be revealed (art. 84 n.º 2) coincide. -/
theorem zona_84_igual_94 (d : Bool) (m : Nat) :
    revelarListaProibido d m = propagandaProibida true d m := by
  simp [revelarListaProibido, propagandaProibida]

/-! ### Art. 95 -/

/-- A person present in the place where the assembleia sits (art. 95). -/
structure PessoaPresente where
  podeVotarNaAssembleia : Bool
  candidato : Bool
  mandatarioOuDelegado : Bool
  agenteComunicacaoSocial : Bool

/-- Source: DL 267/1980 [decreto] art. 95 n.os 1 e 2 (vigor 2006-09-01). The president must order out of the room everyone who
cannot vote there, except candidates, mandatários and delegados of lists and media agents. -/
def deveSair (p : PessoaPresente) : Bool :=
  !p.podeVotarNaAssembleia && !p.candidato && !p.mandatarioOuDelegado && !p.agenteComunicacaoSocial

/-- Conduct of a media agent (art. 95 n.º 3). -/
structure ConductaAgente where
  identificouSeComDocumentoECredencial : Bool
  aproximouSeDasCamarasDeVoto : Bool
  obteveElementosQueViolamSegredoDentroOuAte500m : Bool
  perturbouOActo : Bool

/-- Source: DL 267/1980 [decreto] art. 95 n.º 3 (vigor 2006-09-01). The media agent must identify themselves to the mesa with
proof of profession and credential, not film or approach the voting booths so as to compromise secrecy, not obtain other
material that violates secrecy inside or within 500 m, and not disturb the election. -/
def agenteCumpre (c : ConductaAgente) : Bool :=
  c.identificouSeComDocumentoECredencial && !c.aproximouSeDasCamarasDeVoto
    && !c.obteveElementosQueViolamSegredoDentroOuAte500m && !c.perturbouOActo

/-- Source: DL 267/1980 [decreto] art. 95 n.º 4 (vigor 2006-09-01). Images and reporting material may only be transmitted after
the closing of the assembleia or secção (`encerradaAquela`: the one where they were obtained). -/
def podeTransmitir (encerradaAquela : Bool) : Bool := encerradaAquela

/-- A candidate who cannot vote in the assembleia is still not sent out. -/
theorem candidato_nao_sai (p : PessoaPresente) (h : p.candidato = true) : deveSair p = false := by
  simp [deveSair, h]

/-! ### Art. 97 -/

/-- Colour of the paper of the ballot. -/
inductive CorPapel
  | branco
  | colorido
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 97 n.º 2 (vigor 2026-09-11). The paper is white (n.º 1) except when the election of the
President of the Republic or of the Assembleia da República takes place the same day, when the ballots of the Assembleia
Legislativa Regional are on coloured paper. -/
def corDoPapel (simultaneaComPROuAR : Bool) : CorPapel :=
  if simultaneaComPROuAR then .colorido else .branco

/-- Physical characteristics of a ballot. -/
structure BoletimFisico where
  rectangular : Bool
  cabemTodasAsListas : Bool
  cor : CorPapel
  reciclado : Bool
  liso : Bool
  naoTransparente : Bool

/-- Source: DL 267/1980 [decreto] art. 97 n.os 1 e 2 (vigor 2026-09-11). The ballot is rectangular, large enough for all the lists
of the círculo, on recycled, smooth, non-transparent paper, of the colour fixed by n.º 2. -/
def boletimConforme (simultanea : Bool) (b : BoletimFisico) : Bool :=
  b.rectangular && b.cabemTodasAsListas && b.cor == corDoPapel simultanea && b.reciclado && b.liso
    && b.naoTransparente

/-- Source: DL 267/1980 [decreto] art. 97 n.º 3 (vigor 2026-09-11). Lists are printed in draw order.
The consolidated text cites art. 31; the draw is art. 32 (see the header). -/
def ordemNoBoletimConforme (impressa sorteada : List Nat) : Bool := impressa == sorteada

/-- Source: DL 267/1980 [decreto] art. 97 n.º 3 (vigor 2026-09-11). Symbols respect composition, configuration and proportions
of those registered or annotated. -/
def simboloConforme (compCfgProporcoesRespeitadas : Bool) : Bool := compCfgProporcoesRespeitadas

/-- Source: DL 267/1980 [decreto] art. 97 n.º 4 (vigor 2026-09-11). On the line of each party or coalition there is one blank
square: there are as many squares as lists. -/
def quadradosNoBoletim (listas : Nat) : Nat := listas

/-- Source: DL 267/1980 [decreto] art. 97 n.º 5 (vigor 2026-09-11). The braille matrices are identical to the ballots, with
spaces for the squares of the lists running. -/
def matrizBrailleConforme (identicaAoBoletim : Bool) (espacos listas : Nat) : Bool :=
  identicaAoBoletim && espacos == quadradosNoBoletim listas

/-- Bearers of an expense or duty in art. 97. -/
inductive Entidade
  | regiaoPeloMembroDoGoverno
  | presidenteCamaraMunicipal
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 97 n.º 6 (vigor 2026-09-11). The printing of the ballots and the preparation of the
braille matrices are paid by the Region, through the member of the Regional Government. -/
def encargoImpressao : Entidade := .regiaoPeloMembroDoGoverno

/-- Source: DL 267/1980 [decreto] art. 97 n.º 7 (vigor 2026-09-11). The member of the Government sends the ballots and
matrices to each president of the câmara municipal. -/
def destinatarioBoletins : Entidade := .presidenteCamaraMunicipal

/-- Source: DL 267/1980 [decreto] art. 97 n.º 8 (vigor 2026-09-11). Minimum number of ballots for an assembleia or secção: the
registered electors plus 10 %, rounded up (the statute states no rounding). -/
def boletinsMinimos (inscritos : Nat) : Nat := (11 * inscritos + 9) / 10

/-- Source: DL 267/1980 [decreto] art. 97 n.º 8 (vigor 2026-09-11). Ballots are sent in a closed and sealed envelope, in a number
equal to registered electors plus 10 %, with at least two braille matrices per assembleia or secção. -/
def remessaConforme (boletins inscritos matrizesBraille : Nat) (sobrescritoFechadoELacrado : Bool) : Bool :=
  decide (boletinsMinimos inscritos ≤ boletins) && decide (2 ≤ matrizesBraille) && sobrescritoFechadoELacrado

/-- Source: DL 267/1980 [decreto] art. 97 n.º 10 (vigor 2026-09-11). The unused and the spoiled ballots and the matrices are
returned to the member of the Government on the day after the election. -/
def devolucaoBoletinsTempestiva (diasAposEleicao : Nat) : Bool := diasAposEleicao == 1

/-- `boletinsMinimos` is the least number `b` with `10 * b ≥ 11 * inscritos`. -/
theorem boletinsMinimos_minimo (n : Nat) :
    10 * boletinsMinimos n ≥ 11 * n ∧ ∀ b, 10 * b ≥ 11 * n → b ≥ boletinsMinimos n := by
  unfold boletinsMinimos
  constructor <;> omega

/-- An exact count of "inscritos + 10 %" ballots is possible only when 10 divides the number of voters: the statute does not
say how to round, so `boletinsMinimos` is a reading. -/
theorem boletins_exatos_impossiveis (n : Nat) (h : n % 10 ≠ 0) : ¬ ∃ b, 10 * b = 11 * n := by
  intro ⟨b, hb⟩
  omega

/-! ### Art. 101 -/

/-- Source: DL 267/1980 [decreto] art. 101 n.º 1 (vigor 2006-09-01). Any registered elector of the assembly or any list delegate
may raise doubts and present written complaints, protests or counter-protests. -/
def podeApresentarReclamacao (eleitorInscritoNaAssembleia delegadoDeLista : Bool) : Bool :=
  eleitorInscritoNaAssembleia || delegadoDeLista

/-- Source: DL 267/1980 [decreto] art. 101 n.º 2 (vigor 2006-09-01). The mesa cannot refuse to receive them. -/
def mesaPodeRecusarReceber : Bool := false

/-- Source: DL 267/1980 [decreto] art. 101 n.º 3 (vigor 2006-09-01). The mesa may postpone the deliberation to the end if that
does not affect the normal course of the voting. -/
def deliberacaoPodeFicarParaOFinal (afectaAndamentoDaVotacao : Bool) : Bool := !afectaAndamentoDaVotacao

/-- Source: DL 267/1980 [decreto] art. 101 n.º 4 (vigor 2006-09-01). Deliberation of the mesa (`true` = approved): the side with
an absolute majority of the members present wins; on a tie the president's vote decides; with
neither a majority nor a tie nothing is approved (`false`: no deliberation is taken). -/
def deliberacaoMesa (presentes favor contra : Nat) (presidenteFavor : Bool) : Bool :=
  if presentes < 2 * favor then true else if presentes < 2 * contra then false
  else if favor == contra then presidenteFavor else false

/-- Source: DL 267/1980 [decreto] art. 101 n.º 4 (vigor 2006-09-01). The deliberation must be reasoned. -/
def deliberacaoValida (fundamentada : Bool) : Bool := fundamentada

/-- Without abstentions the rule is the plain majority with the president deciding a tie. -/
theorem deliberacaoMesa_sem_abstencoes (f c : Nat) (p : Bool) :
    deliberacaoMesa (f + c) f c p = votoQualidade f c p := by
  unfold deliberacaoMesa votoQualidade
  by_cases h1 : f + c < 2 * f
  · have : c < f := by omega
    simp [h1, this]
  · by_cases h2 : f + c < 2 * c
    · have : ¬ c < f := by omega
      have : ¬ f = c := by omega
      simp [*]
    · have hfc : f = c := by omega
      subst hfc
      simp [h1]

/-! ### Art. 108, 109 -/

/-- Means of sending the documents to the assembleia de apuramento geral (art. 108). -/
inductive MeioEnvio
  | entregaDoPresidente
  | seguroDoCorreio
  | proprioQueCobraRecibo
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 108 (vigor 2006-09-01). Within 24 hours after the vote the presidents of the assembleias or
secções hand over, or send by registered post or by a messenger who collects a receipt, the actas, the cadernos and
other documents of the election. -/
def envioApuramentoConforme (m : MeioEnvio) (horasAposVotacao : Nat) (receiboCobrado : Bool)
    (enviouActasCadernosEDocumentos : Bool) : Bool :=
  decide (horasAposVotacao ≤ 24) && enviouActasCadernosEDocumentos &&
    match m with
    | .proprioQueCobraRecibo => receiboCobrado
    | _ => true

/-- Source: DL 267/1980 [decreto] art. 109 (vigor 2006-09-01). The assembleia de apuramento geral starts at 9 horas on the second
day after the election (date, minute of the day). -/
def inicioApuramentoGeral (eleicao : Date) : Date × Nat := (eleicao.addDays 2, 9 * 60)

/-! ### Art. 110 -/

/-- Presiding judge of the assembleia de apuramento geral. -/
inductive PresidenteApuramento
  | juizPresidenteCirculoJudicialPontaDelgada
  | juizComarcaSedeDosServicos
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 110 n.os 1 a) e 5 (vigor 2006-09-01). The assembly is presided by the presiding judge of
the Círculo Judicial de Ponta Delgada, or, when the election of the President of the Republic or of the Assembleia da
República is simultaneous, by the judge of the comarca where the services of the member of the
Government sit. The republication of LO 3/2026 reads differently in a); see the header section
"Republication differs from the consolidated text (art. 110)". -/
def presidenteApuramento (simultanea : Bool) : PresidenteApuramento :=
  if simultanea then .juizComarcaSedeDosServicos else .juizPresidenteCirculoJudicialPontaDelgada

/-- Source: DL 267/1980 [decreto] art. 110 n.º 1 (vigor 2006-09-01). Composition of the assembleia: the presiding judge, two
jurists, two mathematics teachers who teach in the Region, nine presidents of assembleias de voto and the secretary
(without a vote). -/
def composicaoApuramentoConforme (juristas professoresMatematica presidentesAssembleiaVoto : Nat)
    (professoresLeccionamNaRegiao : Bool) : Bool :=
  juristas == 2 && professoresMatematica == 2 && presidentesAssembleiaVoto == 9 && professoresLeccionamNaRegiao

/-- Source: DL 267/1980 [decreto] art. 110 n.º 1 (vigor 2006-09-01). Number of members with a vote: president, 2 jurists,
2 teachers and 9 presidents of assembleia de voto (the secretary has none). -/
def membrosComVoto : Nat := 1 + 2 + 2 + 9

/-- Source: DL 267/1980 [decreto] art. 110 n.º 1 a) (vigor 2006-09-01). Decision of the assembly: majority, with the
president's casting vote. -/
def decisaoApuramento (favor contra : Nat) (presidenteFavor : Bool) : Bool :=
  votoQualidade favor contra presidenteFavor

/-- Source: DL 267/1980 [decreto] art. 110 n.º 2 (vigor 2006-09-01). The assembly must be constituted by the antevéspera
(2 days before) of the election, and the designations of c) and d) communicated to the president at least
three days before the election. -/
def constituidaEmTempo (diasAntes : Nat) : Bool := decide (2 ≤ diasAntes)

/-- See `constituidaEmTempo`: communication of the designations in c) and d). -/
def designacoesComunicadasEmTempo (diasAntes : Nat) : Bool := decide (3 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 110 n.º 3 (vigor 2006-09-01). Candidates and mandatários of the lists may attend the
assembleia de apuramento geral, but without a vote. -/
def candidatoVotaNoApuramento : Bool := false

/-- Source: DL 267/1980 [decreto] art. 110 n.º 3 (vigor 2006-09-01). They have, however, the right to complain, protest and
counter-protest. -/
def candidatoPodeReclamarNoApuramento : Bool := true

/-- Source: DL 267/1980 [decreto] art. 110 n.º 4 (vigor 2006-09-01). Members are excused from work during the assembly's
operation, with all rights including pay, if they prove it with a document signed by the president. -/
def dispensaComRetribuicao (membro provouComDocumentoDoPresidente : Bool) : Bool :=
  membro && provouComDocumentoDoPresidente

/-- With 14 voting members, ties are possible and the casting vote always resolves them. -/
theorem apuramento_sempre_decide (favor contra : Nat) (p : Bool) (h : favor + contra = membrosComVoto) :
    decisaoApuramento favor contra p = true ∨ decisaoApuramento contra favor (!p) = true := by
  unfold decisaoApuramento votoQualidade membrosComVoto at *
  cases p <;> simp <;> omega

/-- The members' designations are due before the assembly must be constituted. -/
theorem designacoes_antes_da_constituicao :
    ∀ d, designacoesComunicadasEmTempo d = true → constituidaEmTempo d = true := by
  intro d; unfold designacoesComunicadasEmTempo constituidaEmTempo; simp only [decide_eq_true_eq]; omega

/-! ### Art. 111, 114 -/

/-- Source: DL 267/1980 [decreto] art. 111 n.º 2 (vigor 2006-09-01). If elements of some assembleia are missing, the counting
starts with those received and a new meeting is called within 48 hours; the president takes the steps to repair the
lack. -/
def novaReuniaoNecessaria (faltamElementos : Bool) : Bool := faltamElementos

/-- See `novaReuniaoNecessaria`: the new meeting must be within 48 hours. -/
def novaReuniaoTempestiva (horas : Nat) : Bool := decide (horas ≤ 48)

/-- Source: DL 267/1980 [decreto] art. 111 n.º 3 (vigor 2006-09-01). The counting may be based on telecopies sent by the
presidents of the câmaras municipais. -/
def elementoAceite (viaTelecopiaDoPresidenteDaCamara emOriginal : Bool) : Bool :=
  viaTelecopiaDoPresidenteDaCamara || emOriginal

/-- Source: DL 267/1980 [decreto] art. 114 n.º 1 (vigor 2006-09-01). The apuramento geral must be finished by the 10th day
after the election. -/
def apuramentoConcluidoEmTempo (diasAposEleicao : Nat) : Bool := decide (diasAposEleicao ≤ 10)

/-- Source: DL 267/1980 [decreto] art. 114 n.º 2 (vigor 2006-09-01). If voting is postponed or annulled in any assembleia or
secção, the assembleia de apuramento geral meets on the day following the voting or the recognition of impossibility to
complete the operations of the círculo. -/
def reuniaoComplementar (votacaoOuReconhecimento : Date) : Date := votacaoOuReconhecimento.addDays 1

/-! ### Art. 116 -/

/-- Content of the acta of the apuramento geral. -/
structure ActaApuramento where
  lavradaImediatamente : Bool
  resultados : Bool
  reclamacoesProtestosContraprotestos : Bool
  decisoesSobreEles : Bool

/-- Source: DL 267/1980 [decreto] art. 116 n.º 1 (vigor 2006-09-01). The acta is drawn up immediately and contains the results,
the complaints, protests and counter-protests under art. 110 n.º 3 and the decisions on them. -/
def actaCompleta (a : ActaApuramento) : Bool :=
  a.lavradaImediatamente && a.resultados && a.reclamacoesProtestosContraprotestos && a.decisoesSobreEles

/-- Source: DL 267/1980 [decreto] art. 116 n.º 2 (vigor 2006-09-01). Within two days of the end of the apuramento geral the
president sends, by registered post or by messenger against receipt, two copies of the acta to the CNE and to the
member of the Regional Government (read as two to each). -/
def envioActaConforme (diasAposConclusao exemplaresCNE exemplaresGoverno : Nat) (contraRecibo : Bool) : Bool :=
  decide (diasAposConclusao ≤ 2) && exemplaresCNE == 2 && exemplaresGoverno == 2 && contraRecibo

/-! ### Art. 118 -/

/-- Source: DL 267/1980 [decreto] art. 118 (vigor 2006-09-01). The CNE prepares and publishes the national map within eight days
of receiving the acta. -/
def mapaNacionalTempestivo (diasAposRecepcaoActa : Nat) : Bool := decide (diasAposRecepcaoActa ≤ 8)

/-- Items of the national map. -/
structure MapaNacional where
  eleitoresInscritos : Bool
  votantes : Bool
  votosEmBranco : Bool
  votosNulos : Bool
  votosPorListaComPercentagem : Bool
  mandatosPorLista : Bool
  deputadosEleitos : Bool
  publicadoNaIISerie : Bool

/-- Source: DL 267/1980 [decreto] art. 118 a) a g) (vigor 2006-09-01). The map, published in the Diário da República, 1.ª série,
shows, by círculo and in total, registered electors, voters, blank and null votes, votes with percentage and mandates per
list, and the names of the elected deputies. -/
def mapaCompleto (m : MapaNacional) : Bool :=
  m.eleitoresInscritos && m.votantes && m.votosEmBranco && m.votosNulos && m.votosPorListaComPercentagem
    && m.mandatosPorLista && m.deputadosEleitos && m.publicadoNaIISerie

/-- Source: DL 267/1980 [decreto] art. 118 e) (vigor 2006-09-01). Percentage, in milli-percent and floored, of the votes of a
list over a base that the statute does not state (`base`). -/
def percentagemMilli (votos base : Nat) : Nat := votos * 100000 / base

/-- The choice of base matters: a base of all voters (`votantes`) never gives a larger percentage than a base of valid
votes. -/
theorem percentagem_base_votantes_menor (votos validos votantes : Nat) (hv : 0 < validos) (h : validos ≤ votantes) :
    percentagemMilli votos votantes ≤ percentagemMilli votos validos := by
  unfold percentagemMilli
  exact Nat.div_le_div_left h hv

/-! ### Art. 121 -/

/-- Source: DL 267/1980 [decreto] art. 121 n.º 1 (vigor 2006-09-01). The appeal is filed within 24 hours of the posting of the
edital of art. 115. -/
def recursoApuramentoTempestivo (horasAposEdital : Nat) : Bool := decide (horasAposEdital ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 121 n.º 2 (vigor 2006-09-01). The mandatários, candidates and parties answer within 24
hours of notification. -/
def respostaRecursoTempestiva (horasAposNotificacao : Nat) : Bool := decide (horasAposNotificacao ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 121 n.º 3 (vigor 2006-09-01). The Constitutional Court, in plenary, decides within 48
hours of the end of the response period. -/
def decisaoRecursoTempestiva (horasAposTermoResposta : Nat) : Bool := decide (horasAposTermoResposta ≤ 48)

/-- Latest hour (counted from the posting of the edital) at which the decision is due, given the hour of notification. -/
def horaLimiteDecisao (horaNotificacao : Nat) : Nat := horaNotificacao + 24 + 48

/-- If the appeal is filed in time and the notification is immediate, the decision is due at 96 hours from the posting. -/
theorem decisao_ate_96_horas (horaRecurso horaNotificacao : Nat) (h1 : recursoApuramentoTempestivo horaRecurso = true)
    (h2 : horaNotificacao ≤ horaRecurso) : horaLimiteDecisao horaNotificacao ≤ 96 := by
  unfold recursoApuramentoTempestivo at h1
  simp only [decide_eq_true_eq] at h1
  unfold horaLimiteDecisao
  omega

/-! ### Art. 159-B, 159-C, 160 -/

/-- Source: DL 267/1980 [decreto] art. 159-B (vigor 2015-03-17). Lists that do not respect parity (art. 15-A) and were not
corrected under art. 28 are posted at the door of the court with the indication that they contain irregularities. -/
def listaAfixadaPorParidade (respeitaParidade corrigidaNosTermosDoArt28 : Bool) : Bool :=
  !respeitaParidade && !corrigidaNosTermosDoArt28

/-- Source: DL 267/1980 [decreto] art. 159-B (vigor 2015-03-17). Such lists are communicated to the CNE within 48 hours. -/
def comunicacaoParidadeTempestiva (horas : Nat) : Bool := decide (horas ≤ 48)

/-- Source: DL 267/1980 [decreto] art. 159-C n.º 1 (vigor 2015-03-17). The CNE publishes them on its website within 48 hours of
receiving the communication. -/
def divulgacaoCNETempestiva (horasAposComunicacao : Nat) : Bool := decide (horasAposComunicacao ≤ 48)

/-- Source: DL 267/1980 [decreto] art. 159-C n.º 2 (vigor 2015-03-17). The lists are grouped by the identification of the
proponents. -/
def agrupadasPorProponente {α : Type} (agrupa : α → String) (l : List α) : List α :=
  l.mergeSort (fun a b => agrupa a ≤ agrupa b)

/-- Kinds of certificates. -/
inductive TipoCertidao
  | instrucaoCandidaturas
  | apuramentoGeral
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 160 (vigor 2006-09-01). Certificates for the candidacy files and of the apuramento geral
must be issued, on the request of any interested party, within three days. -/
def certidaoObrigatoria (t : TipoCertidao) : Bool :=
  match t with
  | .instrucaoCandidaturas | .apuramentoGeral => true
  | .outra => false

/-- See `certidaoObrigatoria`: the three-day limit. -/
def certidaoPassadaEmTempo (diasAposRequerimento : Nat) : Bool := decide (diasAposRequerimento ≤ 3)

/-- Total time from the failure to correct a list to its publication by the CNE is at most 96 hours if each step takes its
maximum (each 48-hour period is counted from the previous step). -/
theorem divulgacao_ate_96_horas (a b : Nat) (ha : comunicacaoParidadeTempestiva a = true)
    (hb : divulgacaoCNETempestiva b = true) : a + b ≤ 96 := by
  unfold comunicacaoParidadeTempestiva at ha
  unfold divulgacaoCNETempestiva at hb
  simp only [decide_eq_true_eq] at ha hb
  omega

/-! ### Observed: wrong cross-references in the consolidated text (see the header)

The articles cited in the remissions below are described by what the DB text of each cited article is about. -/

/-- Subjects of the articles cited by the remissions of this batch, as the DB text shows them. -/
inductive Assunto
  | definicaoPropagandaEleitoral
  | temposDeAntena
  | comunicacaoDeJornaisACNE
  | declaracaoDeSalasDeEspectaculos
  | desdobramentoDeAssembleias
  | diaEHoraDasAssembleias
  | ordemDeVotacao
  | reconhecimentoDaImpossibilidadeDeVotar
  deriving DecidableEq, Repr

/-- Subject of art. `art` n.º `n` (`n = 0`: article without numbered paragraph), only for the cited ones; `none` if the
paragraph does not exist. -/
def assuntoDoArtigo : Nat → Nat → Option Assunto
  | 41, _ => some .desdobramentoDeAssembleias
  | 42, 0 => some .diaEHoraDasAssembleias
  | 62, 0 => some .definicaoPropagandaEleitoral
  | 63, 2 => some .temposDeAntena
  | 65, 1 => some .comunicacaoDeJornaisACNE
  | 66, 1 => some .declaracaoDeSalasDeEspectaculos
  | 90, 1 => some .ordemDeVotacao
  | 90, 2 => some .ordemDeVotacao
  | 92, 3 => some .reconhecimentoDaImpossibilidadeDeVotar
  | _, _ => none

/-- The consolidated art. 70 n.º 2 cites art. 62 n.º 2 for the broadcasts; art. 62 has no n.º 2
and the airtime is in art. 63 n.º 2 (the republication cites 63). -/
theorem art70_n2_remissao_62 :
    assuntoDoArtigo 62 2 = none ∧ assuntoDoArtigo 63 2 = some .temposDeAntena := by decide

/-- The consolidated art. 70 n.º 4 cites the declaration of art. 65 n.º 1, which is the newspapers'
communication; the owners' declaration is art. 66 n.º 1 (the republication cites 66). -/
theorem art70_n4_remissao_65 :
    assuntoDoArtigo 65 1 ≠ some .declaracaoDeSalasDeEspectaculos ∧
    assuntoDoArtigo 66 1 = some .declaracaoDeSalasDeEspectaculos := by decide

/-- The consolidated art. 80 n.º 8 cites the hour "prevista no artigo 41.º", which is about
desdobramentos; the hour is in art. 42, as art. 77-A n.º 18 says (the republication cites 42). -/
theorem art80_n8_remissao_41 :
    assuntoDoArtigo 41 1 ≠ some .diaEHoraDasAssembleias ∧ assuntoDoArtigo 42 0 = some .diaEHoraDasAssembleias := by
  decide

/-- The consolidated art. 114 n.º 2 cites art. 90 n.º 3, which does not exist (art. 90 has two
numbers); the recognition of the impossibility is art. 92 n.º 3 (the republication cites 92). -/
theorem art114_n2_remissao_90_n3 :
    assuntoDoArtigo 90 3 = none ∧
    assuntoDoArtigo 92 3 = some .reconhecimentoDaImpossibilidadeDeVotar := by decide

end Law.Acts.DL_267_1980.P002
