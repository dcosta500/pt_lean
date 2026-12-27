import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Auxiliares

/-!
# DL 102-D/2020 (Regime Geral da Gestão de Resíduos, annexes): environmental offences, landfill regime

## Articles formalized (source: `DL 102-D/2020`, consolidated text in `data/dre.sqlite3`)
* `[anexo]` (Anexo I, RGGR) art. 117 (classification of acts as muito grave / grave / leve; the full lettered lists are
  transcribed), art. 118 n.º 2 (who investigates and decides when the arresting entity is not competent).
* `[anexo2]` (Anexo II, landfill regime) art. 4 n.º 1 b) and n.º 2 (what is a landfill and what is excluded), art. 6 (waste that
  may not be landfilled), art. 8 (landfill-reduction targets and how the weight is counted), art. 9 (ban on landfilling
  biodegradable waste from 2026-01-01), art. 10 (temporary deposit and landfill mining), art. 13 (three-level admission procedure),
  art. 15 (suspension of reception), art. 16 (exceptional admission), art. 17 n.ºs 2-5 and 7 (licensing of multi-cell landfills).
* Read with them: annex II, parte A, n.os 1.6.1, 1.6.2 and 2.1 (irregular production, for art. 13);
  annex I, art. 73 n.os 1 and 9 (vistoria, for art. 17 n.º 3 a)).

## Modelling choices and readings
* Art. 117: an act is identified by the number of the paragraph (1, 2, 3) and its letter. Each lettered act is kept as a record
  with its text; revoked letters are `revogada`; letter `bbb)` of n.º 2 has in the DB only the note "[Anterior alínea vv).]" and
  is `semTexto`: a gap of the database, not of the law. `gravidade` returns the class
  (`Law.Coimas.Ambiente.Grav`) of an active act;
  the coima frame is not in this article ("nos termos da Lei-Quadro das Contraordenações Ambientais"), so `coimaEnquadramento`
  just delegates to the frames table of `Law.Coimas.Ambiente` (`t15`), without re-deriving them.
* The annex has no counting rule of its own. The periods of the licensing entity (art. 10 n.º 3, 90
  days; art. 17 n.º 5, 20; annex I art. 73 n.os 1 and 9, 30) are counted in working days, as in an
  administrative procedure (CPA art. 87 c), f)); the other reading, consecutive days, ends them
  earlier. Regional and municipal holidays are not in the calendar.
* A silence has effect only after the last day, and an answer dated after it does not undo it. An
  answer counts on the day `hoje` only if it is dated no later than `hoje`.
* CPA art. 130 n.º 2, under which a decision whose notice is dispatched on the first working day
  after the last day still comes in time, is another reading: the annex does not speak of dispatch.
* Facts left to judgment (impediment "imprevisível", "melhores resultados ambientais", "razões de ordem ou saúde públicas",
  conformity of the project with the RGGR) are `Bool` inputs.
* Art. 4: only n.º 1 b) and n.º 2 are modelled; the other definitions in n.º 1 (a, c-m) are
  definitions of terms without a decidable condition. A useful life of one year ends on the
  corresponding day (Código Civil art. 279 c)), so «superior a um ano» is an end after that day.
  Storage is likewise counted between its two dates: «inferior a» ends before the corresponding
  day. The exclusions of n.º 2 b) and c) are of storage and do not reach an installation that
  disposes by deposit.
* Art. 8: weights are in kilograms (`Nat`). The "35 %" and "10 %" are tested by cross-multiplication.
  «Até 2035» is the date by which the 10 % must be reached: it binds each calendar year from 2035.
* Art. 9: the three cumulative conditions are a), b) (revoked, so absent) and c). Condition c) is read literally as requiring both
  that the waste was subject to a treatment process and that it still has biodegradable characteristics in the terms of the
  despacho; so untreated biodegradable waste is not caught by art. 9 itself (art. 6 e) and other rules apply). This is a
  reading, not claimed as a defect.
* Art. 13: level 2 is owed only for waste regularly produced in one process (parte A n.os 1.6.1,
  1.6.2 and 2.1); each lot of irregular production needs its own basic characterisation. A
  verification is missing only once a year has passed since the characterisation or the previous
  verification; one dated before the characterisation or after the admission is ignored; a past gap
  of over a year is read as cured only by a new characterisation.
* Art. 16 n.º 1: the 90 days are read as a single period, the advance («neste prazo»): consecutive
  days that do not pass from a Sunday or holiday. From a request of 2026-03-02 the last day is 31
  May and the deferral 1 June, so a request at the minimum advance is not yet deemed granted on the
  planned date. Other reading: the silence of an administrative procedure, in working days (last day
  10 July 2026).
* Art. 17 n.º 3 a): a new cell may be operated after a vistoria that finds conformity, or once the
  30 working days have passed without one (annex I art. 73 n.º 9, with its exception for a licence
  of art. 71 n.º 5). Other reading: n.º 3 a) only asks that the vistoria be requested. A vistoria
  that finds non-conformity does not open the cell; the provisional operation of art. 73 n.º 6 is
  left out.
* Art. 17 n.º 5: the silence lets construction start even with changes that require licensing, as
  the letter says (n.º 4 limits only an obstruction). Other reading: the silence does not dispense
  the licensing of those changes.
* Art. 17: the coordination of the licensing entities in n.º 5 ("entidades licenciadoras") is a
  single answer.

## Findings
Four acts of art. 117 cite the wrong number of arts. 11 and 57 of annex I
(`remissoes_do_art117_para_numero_errado`):
* n.º 1 bb): «proibição de proceder à operação de mistura [...] nos termos do n.º 8 do artigo 57.º».
  N.º 8 exempts household fractions from labelling; «É proibida a mistura» is n.º 9.
* n.º 2 ttt): «separação dos resíduos perigosos nos termos do n.º 10 do artigo 57.º». N.º 10 gives
  the exceptions to the prohibition; the duty to separate is n.º 11.
* n.º 2 f): «contabilização autónoma nos termos do n.º 6 do artigo 11.º». N.º 6 is the length of the
  contract; the duty is n.º 8.
* n.º 2 e): «sem sujeição a uma tarifa distinta [...] nos termos do n.º 5 do artigo 11.º». N.º 5
  sends all the waste to the system, and no number of art. 11 asks for a distinct tariff.

Art. 57 n.º 11 itself speaks of a mixture «em violação do disposto no n.º 8». The finding depends on
reading each remission by its number; a reader who follows the words of the act finds the duty in
another number, except in e).
For e) and f) it is a finding on the art. 11 now in the DB, whose wording (DL 205/2026) has effects
from 26 April 2027, by the DB's note. Before that day the earlier art. 11 applies, and its text is
not in the DB: the two remissions may be right for it.

No act has contradictory classes: `ss)` and `tt)` of n.º 2 repeat the obligation of art. 42 in the
same class (redundancy); n.º 2 ooo) and n.º 3 ll) both cite art. 55 n.º 4, but different alíneas.

## Left out
Art. 117's reference-only content (the acts violated are in other provisions of the RGGR / Regulamento MTR and are not
re-stated); art. 118 n.º 1 (competence of the entities of art. 116, whose list is not in this batch); art. 4 n.º 1 a), c)-m)
(plain definitions); art. 10 n.º 2's technical risk assessment; the rest of annex II's parte A
(among it the acceptance certificate of n.os 1.5.3 and 2.9); art. 17 n.º 1 (subjection to
licensing under the RGGR, chapter VIII) and n.º 6 (the application is made under DL 75/2015).
-/

namespace Law.Acts.DL_102_D_2020.P004

open Law
open Law.Coimas.Ambiente (Grav)
open Law.Prazos (addMonths emFalta fimDiasUteis)

/-! ## Art. 117 — Contraordenações ambientais -/

/-- State of a lettered act in the consolidated text. -/
inductive Estado | ativa | revogada | semTexto deriving DecidableEq, Repr

/-- A lettered act (alínea) of art. 117, with the text of the DB. -/
structure Alinea where
  letra : String
  estado : Estado
  texto : String
  deriving Repr

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1 (vigor 2026-11-01). The lettered acts of n.º 1, in the order of the text. -/
def muitoGraves : List Alinea := [
  ⟨"a", .ativa, "A violação das proibições previstas nos n.os 2 e 3 do artigo 4.º;"⟩,
  ⟨"b", .ativa, "O incumprimento de normas estabelecidas nos termos dos n.os 4 e 5 do artigo 35.º;"⟩,
  ⟨"c", .ativa, "A violação da proibição de mistura, na recolha seletiva, entre biorresíduos e outros resíduos, nos termos do n.º 5 do artigo 36.º;"⟩,
  ⟨"d", .ativa, "A violação da proibição de incineração e deposição em aterro dos resíduos recolhidos de forma seletiva nos termos do n.º 10 do artigo 36.º;"⟩,
  ⟨"e", .ativa, "Transferência de resíduos destinados a operações de eliminação ou de valorização identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR, sem obtenção de consentimento por parte de todas as autoridades competentes de destino, de expedição e de trânsito à notificação prévia à autoridade competente de expedição, nos termos das alíneas a) e b) do n.º 1 do artigo 9.º do Regulamento MTR;"⟩,
  ⟨"f", .ativa, "Transferência de resíduos destinados a operações de eliminação ou de valorização identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR, em violação das condições impostas pelas autoridades competentes de destino, de expedição e de trânsito, nos termos do artigo 10.º do Regulamento MTR;"⟩,
  ⟨"g", .ativa, "Transferência de resíduos destinados a operações de eliminação ou a operações de valorização identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR, em violação da decisão de objeção à transferência apresentada pelas autoridades competentes, nos termos do artigo 12.º do Regulamento MTR;"⟩,
  ⟨"h", .ativa, "Transferência de resíduos destinados a operações de eliminação ou de valorização identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR, tendo obtido a autorização das autoridades competentes envolvidas através de falsificação, deturpação ou fraude, nos termos do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"i", .ativa, "Transferência de resíduos destinados a operações de eliminação ou de valorização identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR, sem autorização das autoridades competentes envolvidas, nos termos do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"j", .ativa, "Transferência de resíduos utilizando os procedimentos dos requisitos gerais de informação estabelecidos no artigo 18.º do Regulamento MTR, em que os resíduos não constem dos anexos iii, iii-a ou iii-b, do Regulamento MTR, nos termos do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"k", .ativa, "O incumprimento da obrigação de retoma pelo notificador de facto ou notificador de direito, em caso de transferência ilegal nos termos do n.º 2 do artigo 25.º do Regulamento MTR;"⟩,
  ⟨"l", .ativa, "O incumprimento da obrigação de retoma pelo destinatário, em caso de transferência ilegal nos termos do n.º 8 do artigo 25.º do Regulamento MTR;"⟩,
  ⟨"m", .ativa, "O incumprimento das obrigações previstas no n.º 14 do artigo 25.º do Regulamento MTR pela pessoa que trata da transferência;"⟩,
  ⟨"n", .ativa, "O incumprimento pelo destinatário das obrigações de retoma estipuladas pela autoridade competente, em caso de transferência ilegal nos termos da alínea g) do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"o", .ativa, "Transferência de resíduos para eliminação no alto mar a partir de portos portugueses sem a obtenção da autorização prevista no n.º 1 do artigo 43.º;"⟩,
  ⟨"p", .ativa, "Violação da proibição de exportação de resíduos destinados a eliminação prevista no n.º 1 do artigo 37.º do Regulamento MTR;"⟩,
  ⟨"q", .ativa, "Violação da proibição de exportação de resíduos destinados a valorização prevista no n.º 1 do artigo 39.º ou no n.º 1 do artigo 40.º do Regulamento MTR;"⟩,
  ⟨"r", .ativa, "Violação da proibição de exportação de resíduos prevista nos artigos 48.º ou 49.º do Regulamento MTR;"⟩,
  ⟨"s", .ativa, "Violação da proibição de importação de resíduos destinados a eliminação nos termos do n.º 1 do artigo 50.º do Regulamento MTR;"⟩,
  ⟨"t", .ativa, "Violação da proibição de importação de resíduos destinados a valorização nos termos do n.º 1 do artigo 52.º do Regulamento MTR;"⟩,
  ⟨"u", .ativa, "A permissão da transferência de resíduos da sua instalação, pelo produtor ou detentor, sem os documentos de acompanhamento previstos nos artigos 5.º do Regulamento MTR disponibilizados eletronicamente através do sistema a que se refere o artigo 27.º do Regulamento MTR;"⟩,
  ⟨"v", .ativa, "A transferência de resíduos para países aos quais não se aplica a Decisão da OCDE, destinados a operações de tratamento em instalações, as quais não constam da lista de países para os quais são autorizadas exportações de resíduos não perigosos da União para valorização, referida no artigo 41.º do Regulamento MTR;"⟩,
  ⟨"w", .ativa, "A transferência de resíduos para países aos quais não se aplica a Decisão da OCDE, que não constam da lista de países para os quais são autorizadas exportações de resíduos não perigosos da União para valorização referida no artigo 41.º do Regulamento MTR;"⟩,
  ⟨"x", .ativa, "A transferência de resíduos para países aos quais não se aplica a Decisão da OCDE, em incumprimento do procedimento de controlo de notificação e autorização prévias por escrito, quando indicado na lista de países para os quais são autorizadas exportações de resíduos não perigosos da União para valorização, referida no artigo 41.º do Regulamento MTR;"⟩,
  ⟨"y", .ativa, "O incumprimento, pela pessoa que trata da transferência, das obrigações de retoma quando a transferência não possa ser concluída como previsto, estabelecidas no n.º 1 do artigo 23.º do Regulamento MTR;"⟩,
  ⟨"z", .ativa, "O incumprimento, pelo destinatário, das obrigações de retoma quando a transferência não possa ser concluída como previsto, previstas no n.º 1 do artigo 23.º do Regulamento MTR;"⟩,
  ⟨"aa", .ativa, "O incumprimento, pelo notificador ou pela pessoa que trata da transferência, em transferências de resíduos de Portugal para países fora da União, da obrigação da instalação de tratamento ter sido sujeita a uma auditoria que demonstre que a instalação cumpre os critérios indicados na parte B do anexo x, de acordo com o previsto nos n.os 2 e 5 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"bb", .ativa, "A violação da proibição de proceder à operação de mistura incluindo a diluição de resíduos perigosos nos termos do n.º 8 do artigo 57.º;"⟩,
  ⟨"cc", .ativa, "O exercício não licenciado das atividades de tratamento de resíduos em violação do disposto no n.º 2 do artigo 4.º e nos n.os 1 e 2 do artigo 59.º;"⟩,
  ⟨"dd", .ativa, "A remediação de um solo contaminado, incluindo a sua escavação e transporte, sem prévio licenciamento, bem como a sua remediação em incumprimento da licença de operação de remediação do solo emitida, ao abrigo do artigo 77.º;"⟩,
  ⟨"ee", .ativa, "A realização de operações de gestão de resíduos com base em licença suspensa ou revogada pela entidade licenciadora nos termos do artigo 81.º;"⟩,
  ⟨"ff", .ativa, "A gestão de fluxos específicos de resíduos sem licença ou autorização nos termos do n.º 3 do artigo 90.º;"⟩,
  ⟨"gg", .ativa, "A gestão como subproduto após reversão da desclassificação pela ANR, nos termos do n.º 7 do artigo 91.º;"⟩,
  ⟨"hh", .ativa, "O abandono e a descarga de RCD em local não licenciado ou autorizado para o efeito."⟩]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 2 (vigor 2026-11-01). Acts a) to ee). -/
def gravesAteEe : List Alinea := [
  ⟨"a", .ativa, "O incumprimento, pelos operadores, das prioridades da hierarquia de resíduos nos termos do n.º 1 do artigo 7.º;"⟩,
  ⟨"b", .ativa, "O incumprimento do dever de assegurar a gestão de resíduos, a quem, nos termos do previsto no artigo 9.º, caiba essa responsabilidade;"⟩,
  ⟨"c", .ativa, "O incumprimento do dever de entrega dos resíduos recolhidos ou transportados a operadores de tratamento de resíduos, nos termos do n.º 7 do artigo 9.º;"⟩,
  ⟨"d", .ativa, "O exercício de recolha complementar sem a autorização referida no n.º 3 do artigo 11.º;"⟩,
  ⟨"e", .ativa, "O exercício de recolha complementar sem sujeição a uma tarifa distinta da aplicada no âmbito do serviço público, nos termos do n.º 5 do artigo 11.º;"⟩,
  ⟨"f", .ativa, "O incumprimento pelos sistemas municipais ou multimunicipais da obrigação de assegurar uma contabilização autónoma nos termos do n.º 6 do artigo 11.º;"⟩,
  ⟨"g", .ativa, "A violação, pelo produtor do produto, da obrigação de promover as alterações na conceção do produto nos termos do n.º 2 do artigo 12.º;"⟩,
  ⟨"h", .ativa, "O incumprimento da obrigação de elaboração dos planos municipais, intermunicipais e multimunicipais nos termos do disposto no n.º 2 do artigo 18.º;"⟩,
  ⟨"i", .ativa, "O incumprimento do dever de envio à ANR do plano de minimização resíduos perigosos, nos termos do n.º 1 do artigo 26.º;"⟩,
  ⟨"j", .ativa, "O incumprimento da taxa mínima de incorporação de material reciclado, prevista no n.º 1 do artigo 28.º após a sua aprovação nos termos da portaria prevista no n.º 2 do artigo 28.º;"⟩,
  ⟨"k", .ativa, "O incumprimento da taxa mínima de incorporação de material reciclado, prevista no n.º 5 do artigo 28.º;"⟩,
  ⟨"l", .ativa, "O incumprimento do dever de receção de resíduos pelos municípios nos termos do n.º 3 do artigo 35.º;"⟩,
  ⟨"m", .ativa, "O incumprimento pelos produtores de resíduos das obrigações previstas nas alíneas b) a e) do n.º 2 do artigo 29.º;"⟩,
  ⟨"n", .ativa, "O incumprimento pelos produtores e operadores de gestão de resíduos do dever de assegurar a recolha separada, nos termos do n.º 1 do artigo 36.º;"⟩,
  ⟨"o", .ativa, "O incumprimento pela entidades responsáveis pelo sistema municipal ou multimunicipal de gestão de resíduos urbanos de proceder à recolha seletiva das frações e nos prazos previstos no n.º 2 do artigo 36.º;"⟩,
  ⟨"p", .ativa, "O incumprimento do dever de recolha seletiva pelos operadores nos termos do n.º 3 do artigo 36.º;"⟩,
  ⟨"q", .ativa, "O incumprimento da obrigação de recolha e transporte de resíduos de forma separada prevista no n.º 1 do artigo 38.º;"⟩,
  ⟨"r", .ativa, "O envio, o transporte ou a receção de resíduos para os quais não tenha sido emitida a e-GAR nos termos do n.º 2 do artigo 38.º;"⟩,
  ⟨"s", .ativa, "A emissão de e-GAR, e respetiva autorização, se aplicável, nos termos do n.º 2 do artigo 38.º, após início do transporte;"⟩,
  ⟨"t", .ativa, "O não cumprimento pelo transportador da obrigação de disponibilização da e-GAR, devidamente autorizada pelo produtor ou detentor dos resíduos, se aplicável, quando solicitado pelas autoridades competentes, nos termos da portaria prevista no n.º 4 do artigo 38.º;"⟩,
  ⟨"u", .ativa, "O envio, transporte ou receção de resíduos em território nacional sem que o transporte tenha sido previamente autorizado pelo produtor ou detentor dos resíduos, se aplicável, nos termos da portaria prevista no n.º 4 do artigo 38.º;"⟩,
  ⟨"v", .ativa, "A rejeição de e-GAR sem que tenha ocorrido a correspondente rejeição da carga de resíduos, nos termos da portaria prevista no n.º 4 do artigo 38.º"⟩,
  ⟨"w", .ativa, "A Conclusão de e-GAR sem que tenha ocorrido o transporte físico de resíduos correspondente, nos termos do n.º 2 do artigo 38.º;"⟩,
  ⟨"x", .ativa, "A anulação de e-GAR corretamente preenchida quando tenha ocorrido o correspondente transporte de resíduos, nos termos do n.º 2 do artigo 38.º;"⟩,
  ⟨"y", .ativa, "O transportador, comerciante ou destinatário dos resíduos assumirem-se como produtor ou detentor numa e-GAR exceto quando autorizados pela ANR;"⟩,
  ⟨"z", .ativa, "A aceitação pela instalação de valorização ou eliminação, de resíduos resultantes de uma transferência sem que tenham sido disponibilizadas eletronicamente através do sistema a que se refere o artigo 27.º do Regulamento MTR as informações constantes no documento de acompanhamento referido no n.º 1 do artigo 16.º ou no n.º 4 do artigo 18.º do Regulamento MTR;"⟩,
  ⟨"aa", .ativa, "O incumprimento, pela instalação que efetue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de efetuar nova notificação, nos termos dos n.os 7 e 8 do artigo 15.º do Regulamento MTR;"⟩,
  ⟨"bb", .ativa, "A falta de cumprimento pela instalação intermédia ou não intermédia de valorização ou de eliminação, conforme aplicável, das obrigações previstas nos n.os 5, 6 e 7 do artigo 16.º do Regulamento MTR;"⟩,
  ⟨"cc", .ativa, "O incumprimento, pelo notificador, das obrigações relativas aos documentos de acompanhamento devidas após a autorização de uma transferência, nos termos dos n.os 1 e 2 do artigo 16.º do Regulamento MTR;"⟩,
  ⟨"dd", .ativa, "O incumprimento, pelo notificador, da obrigação de efetuar nova notificação, nos termos do artigo 17.º do Regulamento MTR;"⟩,
  ⟨"ee", .ativa, "A transferência, pelo produtor dos resíduos e/ou pela pessoa que trata da transferência, de resíduos referidos nos n.os 4 e 5 do artigo 4.º do Regulamento MTR, sem que as informações constantes no documento de acompanhamento do anexo vii exigido no artigo 18.º do Regulamento MTR tenham sido disponibilizadas eletronicamente através do sistema a que se refere o artigo 27.º do Regulamento MTR;"⟩,
]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 2 (vigor 2026-11-01). Acts ff) to iii). -/
def gravesFfAteIii : List Alinea := [
  ⟨"ff", .revogada, ""⟩,
  ⟨"gg", .ativa, "A transferência, pela pessoa que trata da transferência, de resíduos referidos nos n.os 4 e 5 do artigo 4.º do Regulamento MTR, com o documento do anexo vii incompleto ou preenchido de forma incorreta no sistema a que se refere o artigo 27.º do Regulamento MTR, nos termos da alínea g) do n.º 26 do artigo 3.º do mesmo Regulamento;"⟩,
  ⟨"hh", .ativa, "A transferência, pela pessoa que trata da transferência, de resíduos referidos nos n.os 4 e 5 do artigo 4.º do Regulamento MTR sem a existência do contrato elaborado nos termos do n.º 10 do artigo 18.º do Regulamento MTR e respetiva submissão eletronicamente através do sistema a que se refere o artigo 27.º do Regulamento MTR, no caso de transferências com origem em território nacional;"⟩,
  ⟨"ii", .ativa, "A transferência, pela pessoa que trata da transferência, de resíduos para análise laboratorial ou ensaios de tratamento experimentais para efeitos de avaliação das características físicas ou químicas dos resíduos ou de determinação da sua adequação para valorização ou eliminação utilizando os requisitos gerais de informação estabelecidos no artigo 18.º do Regulamento MTR, em que não tenha sido respeitado o n.º 5 do artigo 4.º do Regulamento MTR;"⟩,
  ⟨"jj", .ativa, "A violação da proibição de mistura de resíduos durante a transferência prevista no artigo 19.º do Regulamento MTR;"⟩,
  ⟨"kk", .ativa, "A transferência de resíduos efetuada de tal modo que resulte na valorização ou eliminação em violação das regras comunitárias e internacionais, nos termos do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"ll", .ativa, "O incumprimento pelo notificador da obrigação de retoma de resíduos quando a transferência de resíduos não possa ser concluída como previsto, nos termos do n.º 2 do artigo 22.º do Regulamento MTR;"⟩,
  ⟨"mm", .ativa, "O incumprimento pelo notificador identificado de acordo com a hierarquia estabelecida no n.º 6 do artigo 3.º do Regulamento MTR, da obrigação de efetuar nova notificação nos termos dos n.os 5 e 6 do artigo 22.º do Regulamento MTR;"⟩,
  ⟨"nn", .ativa, "A falta de apresentação, pelo notificador inicial, de um pedido devidamente fundamentado ou de novo documento de acompanhamento, quando exigíveis nos termos dos n.os 7 e 8 do artigo 22.º do Regulamento MTR;"⟩,
  ⟨"oo", .ativa, "O incumprimento pelo notificador de facto ou de direito da obrigação de efetuar nova notificação ou de apresentação de pedido devidamente fundamentado, quando exigível, nos termos do n.º 5 do artigo 25.º do Regulamento MTR;"⟩,
  ⟨"pp", .revogada, ""⟩,
  ⟨"qq", .ativa, "O incumprimento, pelo produtor ou pelo notificador ou por outras empresas envolvidas numa transferência e/ou na valorização ou eliminação de resíduos, das obrigações de proteção do ambiente estabelecidas no artigo 59.º do Regulamento MTR;"⟩,
  ⟨"rr", .revogada, ""⟩,
  ⟨"ss", .ativa, "O incumprimento das obrigações relativas à transferência de resíduos por via marítima, previstas no artigo 42.º;"⟩,
  ⟨"tt", .ativa, "O não cumprimento das obrigações relativas à transferência de resíduos por via marítima, previstas no artigo 42.º;"⟩,
  ⟨"uu", .ativa, "A utilização, pelo notificador ou pela pessoa que trata da transferência, de um relatório de auditoria efetuada por uma entidade terceira que não seja independente do notificador ou da pessoa que trata da transferência assim como da instalação auditada, conforme previsto no n.º 3 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"vv", .ativa, "A utilização, pelo notificador ou pela pessoa que trata da transferência, de um relatório de auditoria que não tenha sido efetuada por uma entidade terceira que disponha de qualificações adequadas, de acordo com os requisitos estabelecidos na parte A do anexo x, conforme previsto no n.º 3 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"ww", .ativa, "O incumprimento, pelo notificador ou pela pessoa que trata da transferência, da obrigação de encomendar uma auditoria ad hoc sem demora, caso receba informações fiáveis de que uma instalação deixou de cumprir os critérios estabelecidos na parte B do anexo x, prevista no n.º 5 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"xx", .ativa, "O incumprimento, pelo notificador ou pela pessoa que trate da transferência, da obrigação de cessar imediatamente a exportação de resíduos para uma instalação e/ou informar as autoridades competentes de expedição em causa, no caso de uma auditoria ad hoc demonstrar que essa instalação deixou de cumprir os critérios estabelecidos na parte B do anexo x, conforme previsto no n.º 5 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"yy", .ativa, "O incumprimento, pelo notificador ou pessoa que trata da transferência, da obrigação de apresentação das provas documentais solicitadas por uma autoridade envolvida nas inspeções, e numa língua aceite pelas autoridades em causa, prevista no n.º 9 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"zz", .ativa, "O incumprimento pela instalação de valorização ou pelo laboratório das obrigações previstas no n.º 8 do artigo 18.º do Regulamento MTR;"⟩,
  ⟨"aaa", .ativa, "O incumprimento pela instalação de valorização das obrigações previstas no n.º 9 do artigo 18.º do Regulamento MTR;"⟩,
  ⟨"bbb", .semTexto, "[Anterior alínea vv).]"⟩,
  ⟨"ccc", .ativa, "O incumprimento da obrigação de reciclagem na origem ou de recolha seletiva de biorresíduos e encaminhamento para reciclagem pelos municípios nos termos do n.º 8 do artigo 45.º;"⟩,
  ⟨"ddd", .ativa, "O incumprimento do dever de manutenção e de monitorização ambiental das lixeiras nos termos do n.º 2 do artigo 48.º;"⟩,
  ⟨"eee", .ativa, "A manutenção e a monitorização ambiental das lixeiras em inobservância dos planos aprovados nos termos no n.º 5 do artigo 48.º;"⟩,
  ⟨"fff", .ativa, "O incumprimento do dever de assegurar a gestão de RCD, por quem, nos termos do previsto nos n.os 1, 3 e 10 do artigo 49.º, tenha essa responsabilidade;"⟩,
  ⟨"ggg", .ativa, "O incumprimento das normas para a correta remoção dos materiais contendo amianto, para o acondicionamento dos respetivos RCD com amianto gerados, e para o seu transporte e gestão, nos termos do n.º 8 do artigo 49.º;"⟩,
  ⟨"hhh", .ativa, "O incumprimento pelos produtores e operadores de gestão de RCD do previsto no n.º 10 do artigo 49.º;"⟩,
  ⟨"iii", .ativa, "O incumprimento pelos produtores de RCD do previsto no n.º 11 do artigo 49.º;"⟩,
]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 2 (vigor 2026-11-01). Acts jjj) to oooo). -/
def gravesJjjAteOooo : List Alinea := [
  ⟨"jjj", .ativa, "O incumprimento da obrigação de assegurar, na obra ou em local afeto à mesma, a triagem de RCD ou o seu encaminhamento para operador de gestão licenciado, em violação do disposto nos n.os 1 e 2 do artigo 51.º;"⟩,
  ⟨"kkk", .ativa, "A deposição de RCD em aterro em violação do disposto no n.º 3 do artigo 51.º;"⟩,
  ⟨"lll", .ativa, "A realização de operações de triagem e fragmentação de RCD em instalações que não observem os requisitos técnicos a que estão obrigadas nos termos do n.º 4 do artigo 51.º;"⟩,
  ⟨"mmm", .ativa, "A não elaboração do plano de prevenção e gestão de RCD, nos termos do artigo 55.º;"⟩,
  ⟨"nnn", .ativa, "O incumprimento nas obras particulares sujeitas a licenciamento ou controlo prévio da obrigação de subscrição do termo de responsabilidade, previsto nos n.os 5 e 6 do artigo 54.º;"⟩,
  ⟨"ooo", .ativa, "A inexistência, na obra, de um sistema de acondicionamento em violação do disposto na alínea b) do n.º 1 do artigo 54.º e da alínea b) do n.º 4 do artigo 55.º;"⟩,
  ⟨"ppp", .ativa, "O incumprimento da obrigação de realizar a auditoria de pré-demolição ou a não elaboração do relatório de identificação e avaliação de materiais, nos termos do artigo 55.º-A;"⟩,
  ⟨"qqq", .ativa, "A realização de operações de gestão de resíduos com base em licença transmitida sem observância do procedimento de transmissão de licenças previsto no artigo 80.º;"⟩,
  ⟨"rrr", .ativa, "A produção, recolha, transporte, armazenagem e tratamento de resíduos perigosos realizados em violação do disposto no n.º 1 do artigo 57.º;"⟩,
  ⟨"sss", .ativa, "A errada classificação de perigosidade dos resíduos, nos termos do n.º 2 do artigo 57.º;"⟩,
  ⟨"ttt", .ativa, "O incumprimento do dever de proceder à separação dos resíduos perigosos nos termos do n.º 10 do artigo 57.º;"⟩,
  ⟨"uuu", .ativa, "As operações de gestão de resíduos efetuadas em incumprimento das normas técnicas constantes no regulamento de funcionamento dos CIRVER, previstas nos termos do n.º 1 do artigo 58.º;"⟩,
  ⟨"vvv", .ativa, "O incumprimento pelo operador de tratamento de resíduos das medidas impostas pela entidade licenciadora nas vistorias previstas nos artigos 64.º, 65.º e 73.º;"⟩,
  ⟨"www", .ativa, "A violação das regras gerais relativas à gestão de resíduos previstas nos n.os 1 e 2 do artigo 66.º;"⟩,
  ⟨"xxx", .ativa, "A inexistência de um seguro de responsabilidade civil, previsto no artigo 67.º;"⟩,
  ⟨"yyy", .ativa, "A execução de projeto de instalação ou alteração sem a aprovação referida no artigo 71.º;"⟩,
  ⟨"zzz", .ativa, "O início de exploração de um estabelecimento ou instalação de tratamento de resíduos sem a licença prevista no artigo 74.º ou no artigo 76.º;"⟩,
  ⟨"aaaa", .ativa, "O exercício das atividades de tratamento de resíduos em violação das condições impostas na licença de exploração, nos termos do artigo 63.º;"⟩,
  ⟨"bbbb", .ativa, "A cessação da atividade de operação de gestão de resíduos licenciada sem a aceitação, por parte da entidade licenciadora, de um pedido de renúncia da respetiva licença, nos termos previstos no n.º 4 do artigo 82.º;"⟩,
  ⟨"cccc", .ativa, "A desclassificação como subproduto em incumprimento das condições aplicáveis nos termos dos n.os 4, 5, 9 ou 11 do artigo 91.º;"⟩,
  ⟨"dddd", .ativa, "A não disponibilização da declaração de subproduto pelo produtor, transportador ou utilizador final, nos termos do n.º 4 ou do n.º 9 do artigo 91.º quando solicitado pelas autoridades competentes."⟩,
  ⟨"eeee", .ativa, "O incumprimento das condições previstas nos artigos 92.º e 93.º, relativos ao fim do estatuto de resíduo e outras formas de desclassificação, respetivamente;"⟩,
  ⟨"ffff", .ativa, "O incumprimento da obrigação de submissão de dados no SIRER, em violação do disposto no artigo 98.º;"⟩,
  ⟨"gggg", .ativa, "O incumprimento da obrigação de inscrição no SIRER, em violação do disposto no artigo 97.º;"⟩,
  ⟨"hhhh", .ativa, "A violação da obrigação de facultar informações nos termos do n.º 2 do artigo 100.º;"⟩,
  ⟨"iiii", .ativa, "A violação da obrigação de facultar documentos nos termos do n.º 4 do artigo 100.º;"⟩,
  ⟨"jjjj", .ativa, "A violação da obrigação de facultar informações nos termos do n.º 4 do artigo 104.º;"⟩,
  ⟨"kkkk", .ativa, "O não cumprimento da determinação de realização de auditorias nos termos do n.º 5 do artigo 104.º;"⟩,
  ⟨"llll", .ativa, "O incumprimento do dever de repercussão da TGR nas tarifas e prestações financeiras, nos termos do n.º 3 do artigo 110.º;"⟩,
  ⟨"mmmm", .ativa, "O incumprimento da obrigação de disponibilização da informação prevista na portaria prevista no n.º 1 do artigo 113.º;"⟩,
  ⟨"nnnn", .ativa, "A utilização dos perfis especiais de produtor/detentor de resíduos, referidos na portaria prevista no n.º 2 do artigo 95.º, para fins diferentes dos previstos."⟩,
  ⟨"oooo", .ativa, "A violação da obrigação de facultar informações nos termos do n.º 2 do artigo 113.º"⟩]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 2 (vigor 2026-11-01). The lettered acts of n.º 2, in the order of the text. -/
def graves : List Alinea :=
  gravesAteEe ++ gravesFfAteIii ++ gravesJjjAteOooo

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 3 (vigor 2026-11-01). Acts a) to z). -/
def levesAteZ : List Alinea := [
  ⟨"a", .ativa, "O incumprimento da obrigação de notificação nos termos do disposto no n.º 2 do artigo 6.º-A;"⟩,
  ⟨"b", .ativa, "O incumprimento pelo produtor do produto ou pelas entidades gestoras de fluxos específicos de resíduos do dever de informação previsto na alínea e) do n.º 2 do artigo 13.º;"⟩,
  ⟨"c", .ativa, "O incumprimento pelo detentor de produtos do dever de armazenar e transportar os produtos de forma a permitir a reutilização dos mesmos e dos seus componentes, nos termos do n.º 1 do artigo 22.º;"⟩,
  ⟨"d", .ativa, "A organização da receção de produtos pelo distribuidor de forma que impeça a reutilização dos produtos e dos seus componentes, em violação do disposto no n.º 2 do artigo 22.º;"⟩,
  ⟨"e", .ativa, "O incumprimento pelos estabelecimentos de restauração da adoção de medidas de combate ao desperdício alimentar, nos termos do n.º 1 do artigo 23.º;"⟩,
  ⟨"f", .ativa, "O incumprimento pelas indústrias agroalimentares, empresas de catering, supermercados e hipermercados da adoção de medidas de combate ao desperdício alimentar, nos termos do n.º 2 do artigo 23.º;"⟩,
  ⟨"g", .ativa, "O incumprimento da obrigação de prestação de informação nos termos do n.º 3 do artigo 23.º;"⟩,
  ⟨"h", .ativa, "O incumprimento da proibição prevista no n.º 4 do artigo 23.º;"⟩,
  ⟨"i", .ativa, "O incumprimento pelo produtor de resíduos do dever de fornecer as informações solicitadas nos termos da alínea f) do n.º 2 do artigo 29.º;"⟩,
  ⟨"j", .ativa, "O incumprimento pelos produtores de biorresíduos provenientes das atividades de restauração, distribuição e indústria de separação na origem, nos termos previstos no n.º 1 do artigo 30.º;"⟩,
  ⟨"k", .ativa, "O incumprimento da triagem preliminar de resíduos prevista na alínea c) do n.º 1 do artigo 29.º ou do período máximo de armazenagem de resíduos no local de produção nos termos da alínea a) do n.º 2 do artigo 29.º;"⟩,
  ⟨"l", .ativa, "O incumprimento do período máximo de armazenagem preliminar de resíduos nos termos do n.º 2 do artigo 35.º;"⟩,
  ⟨"m", .ativa, "Incumprimento da obrigação de manutenção das e-GAR durante o período definido na portaria prevista no n.º 4 do artigo 38.º;"⟩,
  ⟨"n", .ativa, "Incumprimento do prazo de 30 dias para conclusão da e-GAR definido na portaria prevista no n.º 4 do artigo 38.º, por parte do produtor ou detentor ou do destinatário dos resíduos;"⟩,
  ⟨"o", .ativa, "A conclusão da e-GAR com dados incorretos, por parte do produtor ou detentor e do destinatário dos resíduos;"⟩,
  ⟨"p", .ativa, "Transporte, carregamento ou descarga de resíduos em condições contrárias aos requisitos técnicos estabelecidos, nomeadamente quanto ao acondicionamento, embalagem, cobertura ou derrame, nos termos legais ou nos termos previstos na portaria referida no n.º 4 do artigo 38.º;"⟩,
  ⟨"q", .ativa, "O incumprimento, por parte do notificador, da obrigação de informação às autoridades competentes de destino, de expedição e de trânsito de alterações essenciais à autorização, nos termos do n.º 1 do artigo 17.º do Regulamento MTR;"⟩,
  ⟨"r", .ativa, "O incumprimento, pelo transportador, da obrigação de assegurar que os documentos referidos nos n.os 1 e 3 do artigo 16.º podem ser disponibilizados por meios alternativos no veículo de transporte, nos termos do n.º 4 do artigo 16.º do Regulamento MTR;"⟩,
  ⟨"s", .ativa, "Transferência de resíduos efetuada, pelo notificador, de um modo que não esteja em conformidade com as informações contidas no documento de notificação ou contidas ou a prestar no documento de acompanhamento, nos termos da alínea d) do n.º 26 do artigo 3.º do Regulamento MTR;"⟩,
  ⟨"t", .revogada, ""⟩,
  ⟨"u", .revogada, ""⟩,
  ⟨"v", .revogada, ""⟩,
  ⟨"w", .ativa, "O incumprimento, pela pessoa que trata da transferência ou pelo destinatário, da obrigação de apresentar uma cópia do contrato, a pedido da autoridade fiscalizadora ou inspetiva, nos termos do n.º 11 do artigo 18.º do Regulamento MTR;"⟩,
  ⟨"x", .ativa, "O incumprimento pelo notificador dos prazos estipulados nos termos dos n.os 4 e 5 do artigo 9.º do Regulamento MTR, na transferência de resíduos identificadas nos n.os 1, 2 e 3 do artigo 4.º do Regulamento MTR;"⟩,
  ⟨"y", .revogada, ""⟩,
  ⟨"z", .ativa, "Não cumprimento, pelo notificador, pela pessoa que trata da transferência, pelo destinatário ou pela instalação que recebe os resíduos, da obrigação de conservação de documentos e informações, nos termos do artigo 20.º do Regulamento MTR;"⟩,
]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 3 (vigor 2026-11-01). Acts aa) to yy). -/
def levesAaAteYy : List Alinea := [
  ⟨"aa", .ativa, "O incumprimento pelo notificador de facto ou de direito da obrigação de preenchimento de novo documento de acompanhamento, nos termos do n.º 9 do artigo 25.º do Regulamento MTR;"⟩,
  ⟨"bb", .ativa, "O incumprimento pelo notificador, pelo destinatário ou pela pessoa que trata da transferência da obrigação de apresentação às autoridades competentes envolvidas de traduções autenticadas nos termos do n.º 2 do artigo 28.º do Regulamento MTR;"⟩,
  ⟨"cc", .ativa, "O incumprimento, pelo transportador, da obrigação de entrega de cópia do documento de acompanhamento, nos termos da alínea c) do artigo 38.º ou da alínea d) do n.º 3 do artigo 51.º do Regulamento MTR;"⟩,
  ⟨"dd", .revogada, ""⟩,
  ⟨"ee", .revogada, ""⟩,
  ⟨"ff", .revogada, ""⟩,
  ⟨"gg", .ativa, "O incumprimento, pelo notificador ou pela pessoa que trata da transferência, da obrigação de notificação à Comissão das auditorias que tenha encomendado, prevista no n.º 7 do artigo 46.º do Regulamento MTR;"⟩,
  ⟨"hh", .ativa, "O incumprimento, pelo notificador ou pela pessoa que trate da transferência, que exporte resíduos para fora da União, da obrigação de disponibilizar anualmente ao público, por via eletrónica, as informações previstas no n.º 10 artigo 46.º do Regulamento MTR;"⟩,
  ⟨"ii", .ativa, "A transferência, pela pessoa que trata da transferência, de resíduos referidos nos n.os 4 e 5 do artigo 4.º do Regulamento MTR, com origem em território nacional, sem o cumprimento dos prazos previstos no n.º 5 do artigo 18.º, através do sistema a que se refere o artigo 27.º do Regulamento MTR;"⟩,
  ⟨"jj", .ativa, "O incumprimento do dever de deposição de resíduos urbanos da responsabilidade do município nos termos do n.º 1 do artigo 45.º;"⟩,
  ⟨"kk", .ativa, "O incumprimento por entidades que efetuem campanhas de recolha de resíduos urbanos sob responsabilidade dos municípios das obrigações previstas nos n.os 3 e 5 do artigo 45.º;"⟩,
  ⟨"ll", .ativa, "O incumprimento do disposto na alínea a) do n.º 4 do artigo 55.º, relativo à incorporação de materiais reciclados em obra;"⟩,
  ⟨"mm", .ativa, "O incumprimento da obrigação de registo de dados nos termos das alíneas e) e f) do n.º 1 do artigo 54.º;"⟩,
  ⟨"nn", .ativa, "A alteração do plano de prevenção e gestão de RCD em violação do disposto no n.º 5 do artigo 55.º;"⟩,
  ⟨"oo", .ativa, "A não disponibilização do plano de prevenção e gestão de RCD nos termos definidos no n.º 6 do artigo 55.º;"⟩,
  ⟨"pp", .ativa, "A emissão de licenças em incumprimento do disposto no artigo 63.º;"⟩,
  ⟨"qq", .ativa, "O incumprimento da obrigação de comunicação da suspensão da atividade e do respetivo reinício à entidade licenciadora, nos termos do n.º 1 do artigo 82.º;"⟩,
  ⟨"rr", .ativa, "O reinício da atividade após um período de inatividade do estabelecimento superior a um ano e inferior a três anos, sem pedido de vistoria, nos termos do n.º 2 do artigo 82.º;"⟩,
  ⟨"ss", .ativa, "O incumprimento dos termos da implementação do acordo previsto no n.º 4 do artigo 32.º;"⟩,
  ⟨"tt", .ativa, "O incumprimento da obrigação de submissão de informação de forma correta e completa nos termos do artigo 99.º;"⟩,
  ⟨"uu", .ativa, "O incumprimento da obrigação de manutenção de registo de dados nos termos do n.º 1 do artigo 100.º;"⟩,
  ⟨"vv", .ativa, "O incumprimento dos prazos de inscrição e submissão de dados nos termos do artigo 101.º;"⟩,
  ⟨"ww", .ativa, "O incumprimento da introdução de dados sobre atividades de tratamento de resíduos nos termos do artigo 102.º"⟩,
  ⟨"xx", .ativa, "O envio e transporte de resíduos com e-GAR incorretamente preenchida, nos termos do n.º 2 do artigo 38.º"⟩,
  ⟨"yy", .ativa, "O incumprimento da obrigação de verificação prevista no n.º 6 do artigo 54.º"⟩]

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 3 (vigor 2026-11-01). The lettered acts of n.º 3, in the order of the text. -/
def leves : List Alinea :=
  levesAteZ ++ levesAaAteYy

/-- The `k`-th letter label of the statute's lettering: a, b, …, z, aa, bb, …, zz, aaa, … (k from 0). -/
def letraNum (k : Nat) : String := String.mk (List.replicate (k / 26 + 1) (Char.ofNat (97 + k % 26)))

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1, 2 e 3 (vigor 2026-11-01). The list of acts of paragraph `n` (1 muito grave,
2 grave, 3 leve). -/
def lista (n : Nat) : List Alinea :=
  match n with
  | 1 => muitoGraves
  | 2 => graves
  | 3 => leves
  | _ => []

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1, 2 e 3 (vigor 2026-11-01). The class of the paragraph: n.º 1 muito grave,
n.º 2 grave, n.º 3 leve. -/
def classeDoNumero (n : Nat) : Option Grav :=
  match n with
  | 1 => some .mg
  | 2 => some .grave
  | 3 => some .leve
  | _ => none

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1, 2 e 3 (vigor 2026-11-01). The class of the act at letter `letra` of paragraph
`n`: defined only when that letter is an active (neither revoked nor textless) act of the list. -/
def gravidade (n : Nat) (letra : String) : Option Grav :=
  if (lista n).any (fun a => a.letra == letra && a.estado == .ativa) then classeDoNumero n else none

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1, 2 e 3 (vigor 2026-11-01). The coima frame is given "nos termos da
Lei-Quadro das Contraordenações Ambientais": the base frame of Lei 50/2006 art. 22 for the class, person and culpa. -/
def coimaEnquadramento (n : Nat) (letra : String) (w : Law.Coimas.Ambiente.Who) (c : Law.Coimas.Ambiente.Cul) :
    Option Law.Coimas.Ambiente.Frame :=
  (gravidade n letra).map (fun g => Law.Coimas.Ambiente.t15 g w c)

/-- Every list follows the lettering without gaps or repetitions: a, …, z, aa, …, zz, aaa, … -/
theorem letras_sequenciais_1 : muitoGraves.map (·.letra) = (List.range 34).map letraNum := by decide
theorem letras_sequenciais_2 : graves.map (·.letra) = (List.range 93).map letraNum := by decide
theorem letras_sequenciais_3 : leves.map (·.letra) = (List.range 51).map letraNum := by decide

/-- Number of active acts of paragraph `n`. -/
def nAtivas (n : Nat) : Nat := ((lista n).filter (·.estado == .ativa)).length

/-- No revoked act in n.º 1; three revoked letters in n.º 2, seven in n.º 3, one textless letter in n.º 2. -/
theorem contagens : nAtivas 1 = 34 ∧ nAtivas 2 = 89 ∧ nAtivas 3 = 44 := by decide

/-- A revoked or textless letter classifies nothing. -/
theorem revogada_sem_gravidade : gravidade 2 "ff" = none ∧ gravidade 3 "t" = none ∧ gravidade 2 "bbb" = none := by decide

/-- Examples of the three classes. -/
theorem exemplos_gravidade :
    gravidade 1 "hh" = some .mg ∧ gravidade 2 "r" = some .grave ∧ gravidade 3 "yy" = some .leve := by decide

/-- The class is a function of the paragraph only: for an active act, class `mg` iff n.º 1, `grave` iff n.º 2, `leve` iff n.º 3. -/
theorem gravidade_segue_o_numero (n : Nat) (l : String) (g : Grav) (h : gravidade n l = some g) :
    classeDoNumero n = some g := by
  unfold gravidade at h
  split at h
  · exact h
  · cases h

/-- Within a class the monetary frames are never lower for a *more* serious class (leve ≤ grave ≤ muito grave) in the maximum
for natural persons, so the numbering of art. 117 is consistent with the frames it delegates to. -/
theorem maximo_cresce_com_gravidade (c : Law.Coimas.Ambiente.Cul) :
    (Law.Coimas.Ambiente.t15 .leve .sing c).hi ≤ (Law.Coimas.Ambiente.t15 .grave .sing c).hi ∧
    (Law.Coimas.Ambiente.t15 .grave .sing c).hi ≤ (Law.Coimas.Ambiente.t15 .mg .sing c).hi := by
  cases c <;> decide

/-- A remission of art. 117 to a paragraph of art. 11 or 57: `citado` is the number the act names,
`dever` the number that holds the duty (`none`: no number of the article holds it). -/
structure Remissao where
  numero : Nat
  letra : String
  artigo : Nat
  citado : Nat
  dever : Option Nat

/-- Source: DL 102-D/2020 [anexo] art. 117 n.º 1 bb), n.º 2 e), f) e ttt) (vigor 2026-11-01). The
remissions whose cited number does not hold the punished duty.

The holders of the duty: art. 57 n.º 9 «É proibida a mistura, incluindo a diluição»; art. 57 n.º 11
«deve proceder-se à sua separação»; art. 11 n.º 8 «asseguram uma contabilização autónoma». -/
def remissoesErradas : List Remissao :=
  [⟨1, "bb", 57, 8, some 9⟩, ⟨2, "ttt", 57, 10, some 11⟩, ⟨2, "f", 11, 6, some 8⟩,
    ⟨2, "e", 11, 5, none⟩]

/-- The words with which the text of an act ends when it cites number `n` of article `artigo`. -/
def fechoRemissao (n artigo : Nat) : String :=
  "nos termos do n.º " ++ toString n ++ " do artigo " ++ toString artigo ++ ".º;"

/-- **Finding.** Each of these active acts ends by citing `citado`, and the duty it punishes is in
another number of that article, or in none. -/
theorem remissoes_do_art117_para_numero_errado :
    remissoesErradas.all (fun r => decide (r.dever ≠ some r.citado) &&
      (lista r.numero).any fun a => a.letra == r.letra && a.estado == .ativa &&
        (fechoRemissao r.citado r.artigo).data.isSuffixOf a.texto.data) = true := by
  decide +kernel

/-! ## Art. 118 — Instrução e decisão dos processos -/

/-- The entities that can investigate and decide. -/
inductive Instrutor | entidadeAutuante | igamaot deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 118 n.º 2 (vigor 1900-01-01). If the arresting entity is competent to investigate, it investigates
and decides (n.º 1 gives the competence to the entities of art. 116); otherwise the IGAMAOT investigates and decides, and must tell
the arresting entity of its decisions. -/
def instrutorEDecisor (autuanteCompetenteParaInstruir : Bool) : Instrutor :=
  if autuanteCompetenteParaInstruir then .entidadeAutuante else .igamaot

/-- Source: DL 102-D/2020 [anexo] art. 118 n.º 2 (vigor 1900-01-01). The IGAMAOT must communicate its decision to the arresting entity
exactly when it took over the case. -/
def deveComunicarDecisao (autuanteCompetenteParaInstruir : Bool) : Bool :=
  instrutorEDecisor autuanteCompetenteParaInstruir == .igamaot

theorem igamaot_so_se_autuante_incompetente (b : Bool) :
    instrutorEDecisor b = .igamaot ↔ b = false := by
  cases b <;> simp [instrutorEDecisor]

/-! ## Anexo II, art. 4 — Definições (aterro) -/

/-- Why a place is used to store waste before its destination. -/
inductive FimArmazenagem | valorizacao | eliminacao deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo2] art. 4 n.º 1 b) (vigor 1900-01-01). An installation is a landfill
(before the exclusions of n.º 2) if it disposes of waste by deposit above or below the natural
surface (including the producer's own disposal sites), or it is a permanent installation (useful
life, from `inicioVida` to `fimVida`, over one year) used for temporary storage. -/
def aterroAntesDeExclusoes (eliminaPorDeposicao : Bool) (inicioVida fimVida : Date)
    (usadaParaArmazenagemTemporaria : Bool) : Bool :=
  eliminaPorDeposicao ||
    (decide (addMonths inicioVida 12 < fimVida) && usadaParaArmazenagemTemporaria)

/-- Source: DL 102-D/2020 [anexo2] art. 4 n.º 2 (vigor 1900-01-01). Exclusions: a) installations
where waste is unloaded to prepare it for transport elsewhere; b) storage before valorização for
less than three years; c) storage before eliminação for less than one year. The storage runs from
`entrada` to `saida`. -/
def excluidaDeAterro (descargaParaPrepararTransporte : Bool) (fim : Option FimArmazenagem)
    (entrada saida : Date) : Bool :=
  descargaParaPrepararTransporte ||
  match fim with
  | some .valorizacao => decide (saida < addMonths entrada 36)
  | some .eliminacao => decide (saida < addMonths entrada 12)
  | none => false

/-- Source: DL 102-D/2020 [anexo2] art. 4 n.º 1 b) e n.º 2 (vigor 1900-01-01). Landfill: meets n.º 1
b) and is not excluded by n.º 2, whose storage exclusions b) and c) are not asked of an
installation that disposes by deposit. -/
def eAterro (eliminaPorDeposicao : Bool) (inicioVida fimVida : Date)
    (usadaParaArmazenagemTemporaria descargaParaPrepararTransporte : Bool)
    (fim : Option FimArmazenagem) (entrada saida : Date) : Bool :=
  aterroAntesDeExclusoes eliminaPorDeposicao inicioVida fimVida usadaParaArmazenagemTemporaria &&
    !excluidaDeAterro descargaParaPrepararTransporte
      (if eliminaPorDeposicao then none else fim) entrada saida

/-- Cliffs of n.º 2, for a storage from 2 March 2026: exactly one year before eliminação, or exactly
three before valorização, is not excluded; the two thresholds differ. -/
theorem limiares_armazenagem :
    [1, 2].map (fun d =>
      excluidaDeAterro false (some .eliminacao) ⟨2026, 3, 2⟩ ⟨2027, 3, d⟩) = [true, false] ∧
    [1, 2].map (fun d =>
      excluidaDeAterro false (some .valorizacao) ⟨2026, 3, 2⟩ ⟨2029, 3, d⟩) = [true, false] ∧
    excluidaDeAterro false (some .valorizacao) ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = true := by
  decide +kernel

/-- A site that stores for valorização for two years is excluded even if it is a permanent
installation used for temporary storage: the exclusion of n.º 2 b) prevails over n.º 1 b) ii). -/
theorem armazenagem_curta_valorizacao_nao_e_aterro :
    eAterro false ⟨2026, 1, 1⟩ ⟨2030, 1, 1⟩ true false (some .valorizacao)
      ⟨2026, 1, 1⟩ ⟨2028, 1, 1⟩ = false := by
  decide +kernel

/-- A permanent storage installation that keeps waste for valorização three years or more is a
landfill. -/
theorem armazenagem_longa_valorizacao_e_aterro :
    eAterro false ⟨2026, 1, 1⟩ ⟨2030, 1, 1⟩ true false (some .valorizacao)
      ⟨2026, 1, 1⟩ ⟨2029, 1, 1⟩ = true := by
  decide +kernel

/-- No storage period takes an installation that disposes by deposit out of the definition. -/
theorem eliminacao_por_deposicao_e_aterro (i f entrada saida : Date) (u : Bool)
    (fim : Option FimArmazenagem) : eAterro true i f u false fim entrada saida = true := by
  simp [eAterro, aterroAntesDeExclusoes, excluidaDeAterro]

/-- A life of one year and ten days is over one year; a life of exactly one year is not. -/
example :
    eAterro false ⟨2026, 3, 2⟩ ⟨2027, 3, 12⟩ true false none ⟨2026, 3, 2⟩ ⟨2027, 3, 12⟩ = true ∧
    eAterro false ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ true false none ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = false := by
  decide +kernel

/-! ## Anexo II, art. 6 — Resíduos não admissíveis em aterros -/

/-- Characteristics of a waste relevant for art. 6. -/
structure Residuo where
  liquido : Bool
  explosivoCorrosivoOxidanteInflamavel : Bool
  hospitalarRiscoInfecioso : Bool
  pneuUsado : Bool
  pneuUtilizacaoComoProtecaoAutorizada : Bool
  pneuDiametroExteriorMm : Nat
  recolhidoSelectivamentePrepReutilizacaoReciclagem : Bool
  resultaDeTratamentoSubsequenteARecolhaSeletiva : Bool
  aterroDaOsMelhoresResultadosAmbientais : Bool

/-- Source: DL 102-D/2020 [anexo2] art. 6 a) a e) (vigor 1900-01-01). A waste may not be landfilled if it is: a) liquid; b) explosive, corrosive,
oxidising, highly flammable or flammable under the cited regulations; c) infectious hospital waste; d) used tyres, except tyres
authorised as protection in landfills and tyres with outer diameter over 1400 mm; e) selectively collected for reuse preparation
and recycling, except waste from subsequent treatment of the selective collection (e.g. sorting) whose landfilling gives the best
environmental results under the waste hierarchy. -/
def proibidoEmAterro (r : Residuo) : Bool :=
  r.liquido || r.explosivoCorrosivoOxidanteInflamavel || r.hospitalarRiscoInfecioso ||
  (r.pneuUsado && !r.pneuUtilizacaoComoProtecaoAutorizada && !decide (1400 < r.pneuDiametroExteriorMm)) ||
  (r.recolhidoSelectivamentePrepReutilizacaoReciclagem &&
    !(r.resultaDeTratamentoSubsequenteARecolhaSeletiva && r.aterroDaOsMelhoresResultadosAmbientais))

/-- Tyres of exactly 1400 mm are still banned; only strictly above 1400 mm are allowed (alínea d). -/
theorem pneu_1400_ainda_proibido (r : Residuo) (h : r.pneuUsado = true) (h2 : r.pneuUtilizacaoComoProtecaoAutorizada = false)
    (h3 : r.pneuDiametroExteriorMm = 1400) : proibidoEmAterro r = true := by
  simp [proibidoEmAterro, h, h2, h3]

/-- A selectively collected waste that is not itself a residue of subsequent treatment can never be landfilled. -/
theorem recolha_seletiva_sem_tratamento_proibida (r : Residuo) (h : r.recolhidoSelectivamentePrepReutilizacaoReciclagem = true)
    (h2 : r.resultaDeTratamentoSubsequenteARecolhaSeletiva = false) : proibidoEmAterro r = true := by
  simp [proibidoEmAterro, h, h2]

/-! ## Anexo II, art. 8 — Metas -/

/-- Municipal waste weights of the calendar year `ano`, in kg. -/
structure AnoResiduosUrbanos where
  ano : Nat
  produzidos : Nat
  depositadosEmAterro : Nat
  residuosDeTratamentoAnteriorAReciclagemOuValorizacaoDepositados : Nat
  eliminadosPorIncineracao : Nat
  residuosDeEstabilizacaoDaFracaoBiodegradavelParaAterro : Nat
  residuosDeOperacoesDeReciclagemOuValorizacaoDepositados : Nat
  enviadosParaAterroNoutroEstadoOuExportados : Nat

/-- Source: DL 102-D/2020 [anexo2] art. 8 n.º 2 a) a d) e n.º 3 (vigor 1900-01-01). Weight reported as landfilled: direct landfilling, plus residues of
pre-treatment (sorting, mechanical-biological treatment) later landfilled (b), plus waste disposed by incineration and the output of
stabilisation of the biodegradable fraction for later landfill (c), plus waste sent to another Member State or exported for
landfilling (n.º 3, counted for the State where produced); not including residues of recycling or valorisation operations later
landfilled (d). -/
def pesoComunicadoEmAterro (a : AnoResiduosUrbanos) : Nat :=
  a.depositadosEmAterro + a.residuosDeTratamentoAnteriorAReciclagemOuValorizacaoDepositados + a.eliminadosPorIncineracao +
    a.residuosDeEstabilizacaoDaFracaoBiodegradavelParaAterro + a.enviadosParaAterroNoutroEstadoOuExportados

/-- Source: DL 102-D/2020 [anexo2] art. 8 n.º 1 b) (vigor 1900-01-01). The years bound by the 10 %
target: «Até 2035» it must be reached, so 2035 and those after it. -/
def anoSujeitoAMeta2035 (ano : Nat) : Bool := decide (2035 ≤ ano)

/-- Source: DL 102-D/2020 [anexo2] art. 8 n.º 1 b) e n.º 2 (vigor 1900-01-01). In a bound year, the
weight landfilled is at most 10 % of the weight of municipal waste produced; before 2035 the target
is not yet owed. -/
def metaAterro2035 (a : AnoResiduosUrbanos) : Bool :=
  !anoSujeitoAMeta2035 a.ano || decide (100 * pesoComunicadoEmAterro a ≤ 10 * a.produzidos)

/-- Source: DL 102-D/2020 [anexo2] art. 8 n.º 1 a) (vigor 1900-01-01). Biodegradable municipal waste destined for landfill must not exceed 35 % of the
weight of biodegradable municipal waste produced in 1995. -/
def metaBiodegradaveis (biodegradaveisParaAterro biodegradaveisProduzidosEm1995 : Nat) : Bool :=
  decide (100 * biodegradaveisParaAterro ≤ 35 * biodegradaveisProduzidosEm1995)

/-- Residues of recycling operations (d) do not count: changing them never changes the verdict. -/
theorem residuos_reciclagem_nao_contam (a : AnoResiduosUrbanos) (x : Nat) :
    metaAterro2035 { a with residuosDeOperacoesDeReciclagemOuValorizacaoDepositados := x } = metaAterro2035 a := rfl

/-- Incineration for disposal counts as landfilled (c): more of it can only break the target. -/
theorem incineracao_so_piora (a : AnoResiduosUrbanos) (x : Nat) (h : a.eliminadosPorIncineracao ≤ x)
    (hm : metaAterro2035 { a with eliminadosPorIncineracao := x } = true) : metaAterro2035 a = true := by
  simp only [metaAterro2035, pesoComunicadoEmAterro, Bool.or_eq_true, decide_eq_true_eq]
    at hm ⊢
  exact hm.imp_right (by omega)

/-- Exports for landfilling count for the producing State (n.º 3): exporting does not help to meet the target. -/
theorem exportacao_conta (a : AnoResiduosUrbanos) (x : Nat) :
    pesoComunicadoEmAterro { a with enviadosParaAterroNoutroEstadoOuExportados := a.enviadosParaAterroNoutroEstadoOuExportados + x }
      = pesoComunicadoEmAterro a + x := by
  simp only [pesoComunicadoEmAterro]; omega

/-- With zero production a bound year meets the target only if nothing is reported as landfilled. -/
theorem meta_sem_producao (a : AnoResiduosUrbanos) (h : a.produzidos = 0) (hano : 2035 ≤ a.ano) :
    metaAterro2035 a = true ↔ pesoComunicadoEmAterro a = 0 := by
  simp [metaAterro2035, anoSujeitoAMeta2035, h, hano]
  omega

/-- The target is owed from 2035 on, and not in 2021. -/
example : [2021, 2034, 2035, 2036].map anoSujeitoAMeta2035 = [false, false, true, true] := by
  decide

/-! ## Anexo II, art. 9 — Desvio de resíduos biodegradáveis -/

/-- Source: DL 102-D/2020 [anexo2] art. 9 (vigor 2024-03-27). From 1 January 2026 it is forbidden to landfill biodegradable waste that
cumulatively (a) has a LER code in the despacho and (c), having been subject to a treatment process, still has biodegradable
characteristics in the terms of the despacho (b is revoked), save unforeseeable technical impediments immediately communicated to the
licensing entity. -/
def depositoBiodegradavelProibido (dataDeposito : Date) (codigoLERNoDespacho sujeitoATratamento aindaBiodegradavelNosTermosDoDespacho
    impedimentoTecnicoImprevisivel comunicadoImediatamenteAEntidadeLicenciadora : Bool) : Bool :=
  decide (⟨2026, 1, 1⟩ ≤ dataDeposito) && codigoLERNoDespacho && sujeitoATratamento && aindaBiodegradavelNosTermosDoDespacho &&
    !(impedimentoTecnicoImprevisivel && comunicadoImediatamenteAEntidadeLicenciadora)

/-- Before 2026-01-01 the ban of art. 9 never applies. -/
theorem sem_proibicao_antes_de_2026 (d : Date) (h : d < ⟨2026, 1, 1⟩) (a b c e f : Bool) :
    depositoBiodegradavelProibido d a b c e f = false := by
  have : ¬ (⟨2026, 1, 1⟩ ≤ d) := by
    intro hh; exact absurd h (Nat.not_lt.mpr hh)
  simp [depositoBiodegradavelProibido, this]

/-- An uncommunicated impediment does not exempt, however unforeseeable. -/
theorem impedimento_nao_comunicado_nao_isenta (d : Date) (h : ⟨2026, 1, 1⟩ ≤ d) :
    depositoBiodegradavelProibido d true true true true false = true := by
  simp [depositoBiodegradavelProibido, h]

/-! ## Anexo II, art. 10 — Recuperação de resíduos valorizáveis -/

/-- A dated answer of a public entity: `favoravel` grants the request, or, for art. 17, does not
obstruct, and for a vistoria finds conformity. -/
structure Resposta where
  data : Date
  favoravel : Bool

/-- The answer is favourable and already exists on the day `hoje`. -/
def decididoAFavor (resposta : Option Resposta) (hoje : Date) : Bool :=
  resposta.any fun r => r.favoravel && decide (r.data ≤ hoje)

/-- Source: DL 102-D/2020 [anexo2] art. 10 n.º 3 (vigor 1900-01-01). Deferral by silence: on the day
`hoje`, the 90 working days after receipt have passed with no answer dated within them. -/
def deferidoTacitamente90 (rececao : Date) (resposta : Option Resposta) (hoje : Date) : Bool :=
  emFalta (fimDiasUteis rececao 90) hoje (resposta.map (·.data))

/-- Source: DL 102-D/2020 [anexo2] art. 10 n.º 3 (vigor 1900-01-01). The operations of n.ºs 1 and 2
need prior authorisation of the licensing entity, on the operator's request: express favourable
decision or tacit deferral. -/
def operacaoAutorizada (rececao : Date) (resposta : Option Resposta) (hoje : Date) : Bool :=
  decididoAFavor resposta hoje || deferidoTacitamente90 rececao resposta hoje

/-- Source: DL 102-D/2020 [anexo2] art. 10 n.º 1 (vigor 1900-01-01). Temporary deposit of valorizable waste: in exceptional situations (e.g. temporary
technical incapacity of the complementary treatment plant), for at most 180 days, in a duly signed place of the cell, with effective
separation from the other landfilled waste, and (n.º 3) with prior authorisation. -/
def depositoTemporarioAdmitido (situacaoExcecional : Bool) (dias : Nat) (localSinalizado separacaoEfetiva autorizado : Bool) : Bool :=
  situacaoExcecional && decide (dias ≤ 180) && localSinalizado && separacaoEfetiva && autorizado

/-- Source: DL 102-D/2020 [anexo2] art. 10 n.º 2 (vigor 1900-01-01). Landfill mining (removal of waste with valorisation potential) is allowed if it
guarantees no increased risk to health or environment (explosion, odours, leachates), and (n.º 3) with prior authorisation. -/
def mineracaoDeAterroAdmitida (semRiscosAcrescidos autorizada : Bool) : Bool := semRiscosAcrescidos && autorizada

/-- Source: DL 102-D/2020 [anexo2] art. 10 n.º 4 (vigor 1900-01-01). In the case of n.º 1 the operator must tell the licensing entity the start date of
removal at least five days in advance (and the foreseen end date). -/
def avisoRemocaoAtempado (dataAviso dataInicioRemocao : Date) (indicouDataPrevistaDeConclusao : Bool) : Bool :=
  decide (dataAviso.addDays 5 ≤ dataInicioRemocao) && indicouDataPrevistaDeConclusao

/-- 180 days is allowed, 181 is not. -/
theorem deposito_180_dias :
    depositoTemporarioAdmitido true 180 true true true = true ∧ depositoTemporarioAdmitido true 181 true true true = false := by decide

/-- An answer dated after the last day, even a refusal, does not undo the authorisation. -/
theorem resposta_tardia_nao_desfaz_autorizacao (rececao hoje : Date) (r : Resposta)
    (htarde : ¬ r.data ≤ fimDiasUteis rececao 90) (hpassou : fimDiasUteis rececao 90 < hoje) :
    operacaoAutorizada rececao (some r) hoje = true := by
  simp [operacaoAutorizada, deferidoTacitamente90, emFalta, htarde, hpassou]

/-- Received on 2 March 2026, the last day is 10 July: a refusal of 1 July blocks, one of 18
September comes too late. -/
example :
    fimDiasUteis ⟨2026, 3, 2⟩ 90 = ⟨2026, 7, 10⟩ ∧
    [10, 11].map (fun d => operacaoAutorizada ⟨2026, 3, 2⟩ none ⟨2026, 7, d⟩) = [false, true] ∧
    operacaoAutorizada ⟨2026, 3, 2⟩ (some ⟨⟨2026, 7, 1⟩, false⟩) ⟨2026, 9, 18⟩ = false ∧
    operacaoAutorizada ⟨2026, 3, 2⟩ (some ⟨⟨2026, 9, 18⟩, false⟩) ⟨2026, 9, 18⟩ = true := by
  decide +kernel

/-! ## Anexo II, art. 13 — Procedimento de admissão -/

/-- How the waste is produced (annex II, parte A, n.º 1.4). -/
inductive Producao | regular | irregular deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo2] art. 13 b) (vigor 1900-01-01). Level 2 is in order on the day
`dia`: each verification made by then came within a year of the previous one, the first within a
year of the characterisation, and no year has passed since the last. `verifs` is in chronological
order. -/
def nivel2Regular (caracterizacao : Date) (verifs : List Date) (dia : Date) : Bool :=
  let feitas := verifs.filter fun v => decide (caracterizacao ≤ v) && decide (v ≤ dia)
  (List.zip (caracterizacao :: feitas) feitas).all
    (fun p => decide (p.1 ≤ p.2) && decide (p.2 ≤ addMonths p.1 12)) &&
  decide (dia ≤ addMonths (feitas.getLast?.getD caracterizacao) 12)

/-- Source: DL 102-D/2020 [anexo2] art. 13 a), b), c) (vigor 1900-01-01). Admission needs the basic
characterisation (level 1) and the on-site verification (level 3); level 2 is asked only of waste
regularly produced (annex II, parte A, n.os 1.6.2 and 2.1). For irregular production,
`nivel1Feito` and `caracterizacao` are those of the lot (n.º 1.6.1). -/
def admissaoPrevia (producao : Producao) (nivel1Feito nivel3Feito : Bool) (caracterizacao : Date)
    (verifs : List Date) (dataAdmissao : Date) : Bool :=
  nivel1Feito && nivel3Feito && decide (caracterizacao ≤ dataAdmissao) &&
    (producao == .irregular || nivel2Regular caracterizacao verifs dataAdmissao)

/-- Characterised on 10 March 2025: with no verification the waste enters up to 10 March 2026, and
a verification of 2020 does not count; an irregular lot needs none. -/
example :
    admissaoPrevia .regular true true ⟨2025, 3, 10⟩ [] ⟨2025, 4, 1⟩ = true ∧
    [10, 11].map (fun d =>
      admissaoPrevia .regular true true ⟨2025, 3, 10⟩ [⟨2020, 3, 10⟩] ⟨2026, 3, d⟩) =
      [true, false] ∧
    admissaoPrevia .irregular true true ⟨2025, 3, 10⟩ [] ⟨2026, 3, 11⟩ = true := by
  decide +kernel

/-- Example: characterisation on 2025-03-10, verified on 2026-03-10 and 2027-03-10: admission on
2027-06-01 is allowed; on 2028-03-11 it is not (the last verification is more than a year old). -/
theorem exemplo_nivel2 :
    admissaoPrevia .regular true true ⟨2025,3,10⟩ [⟨2026,3,10⟩, ⟨2027,3,10⟩] ⟨2027,6,1⟩ = true ∧
    admissaoPrevia .regular true true ⟨2025,3,10⟩ [⟨2026,3,10⟩, ⟨2027,3,10⟩] ⟨2028,3,11⟩ =
      false := by
  decide +kernel

/-! ## Anexo II, art. 15 — Suspensão da receção -/

/-- Source: DL 102-D/2020 [anexo2] art. 15 (vigor 1900-01-01). The operator must suspend reception when the maximum capacity set in the licence has been
reached. -/
def deveSuspenderRececao (capacidadeMaximaLicenca quantidadeDepositada : Nat) : Bool :=
  decide (capacidadeMaximaLicenca ≤ quantidadeDepositada)

/-- Source: DL 102-D/2020 [anexo2] art. 15 (vigor 1900-01-01). The licensing entity must be informed with at least 48 hours' notice. -/
def avisoSuspensaoAtempado (horasDeAntecedencia : Nat) : Bool := decide (48 ≤ horasDeAntecedencia)

/-! ## Anexo II, art. 16 — Admissão excecional -/

/-- Source: DL 102-D/2020 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). Deferral by silence: on the day
`hoje`, the 90 consecutive days after the request have passed with no answer dated within them. -/
def deferimentoPresumido (dataPedido : Date) (resposta : Option Resposta) (hoje : Date) : Bool :=
  emFalta (dataPedido.addDays 90) hoje (resposta.map (·.data))

/-- Source: DL 102-D/2020 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). The request must be made by the operator at least 90 days before the planned
admission of the waste. -/
def pedidoAtempado (dataPedido dataPrevistaAdmissao : Date) : Bool :=
  decide (dataPedido.addDays 90 ≤ dataPrevistaAdmissao)

/-- Source: DL 102-D/2020 [anexo2] art. 16 n.º 2 (vigor 1900-01-01). At the request of judicial, police or other competent public entities, the entity may
authorise the exceptional admission without licensing, on grounds of public order or health. -/
def dispensaDeLicenciamentoAutorizavel (pedidoDeEntidadeJudicialPoliciaOuPublicaCompetente razoesDeOrdemOuSaudePublicas
    autorizacaoDaEntidadeLicenciadora : Bool) : Bool :=
  pedidoDeEntidadeJudicialPoliciaOuPublicaCompetente && razoesDeOrdemOuSaudePublicas && autorizacaoDaEntidadeLicenciadora

/-- Source: DL 102-D/2020 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). The exceptional admission can
happen only after a favourable decision, or after tacit deferral under n.º 1. -/
def admissaoExcecionalPermitida (dataPedido : Date) (resposta : Option Resposta) (hoje : Date) :
    Bool :=
  decididoAFavor resposta hoje || deferimentoPresumido dataPedido resposta hoje

/-- On the last day of the 90 there is no deferral yet: a request filed at the minimum advance is
not deemed granted on the planned date of admission. -/
theorem sem_deferimento_no_ultimo_dia (p : Date) (r : Option Resposta) :
    deferimentoPresumido p r (p.addDays 90) = false :=
  Law.Prazos.nada_em_falta_no_prazo _ _ _ (Nat.lt_irrefl _)

/-- A request of 2 March 2026 for 31 May is in time and deemed granted on 1 June, when the 90
working days of art. 10 n.º 3 are still running; a refusal of 200 days later changes nothing. -/
example :
    pedidoAtempado ⟨2026, 3, 2⟩ ⟨2026, 5, 31⟩ = true ∧
    admissaoExcecionalPermitida ⟨2026, 3, 2⟩ none ⟨2026, 5, 31⟩ = false ∧
    admissaoExcecionalPermitida ⟨2026, 3, 2⟩ none ⟨2026, 6, 1⟩ = true ∧
    deferidoTacitamente90 ⟨2026, 3, 2⟩ none ⟨2026, 6, 1⟩ = false ∧
    admissaoExcecionalPermitida ⟨2026, 3, 2⟩ (some ⟨⟨2026, 9, 18⟩, false⟩) ⟨2026, 9, 18⟩ =
      true := by
  decide +kernel

/-! ## Anexo II, art. 17 — Licenciamento -/

/-- Source: DL 102-D/2020 [anexo2] art. 17 n.º 2 e n.º 7 (vigor 2024-03-27). The licence application may be granted only if the project meets art. 69 RGGR and annex I, the
entities of art. 70 RGGR and the regional health authority were consulted, and the APA's opinion on water resources (binding) is
favourable. -/
def licencaPodeSerConcedida (projetoCumpreArt69RGGR projetoCumpreAnexoI consultasFeitas parecerHidricoAPAFavoravel : Bool) : Bool :=
  projetoCumpreArt69RGGR && projetoCumpreAnexoI && consultasFeitas && parecerHidricoAPAFavoravel

/-- Source: DL 102-D/2020 [anexo2] art. 17 n.º 3 a) (vigor 2024-03-27); [anexo] art. 73 n.ºs 1 e 9
(vigor 1900-01-01). A new cell may be operated, once the vistoria is requested, after one that
finds conformity, or after 30 working days without one.

`faltamDecisoesDoArt71`: the installation licence came under art. 71 n.º 5 and a decision or
opinion left for later is not yet given favourably, so the 30 days deem nothing (art. 73 n.º 9). -/
def podeExplorarNovaCelula (requerimento : Option Date) (vistoria : Option Resposta)
    (faltamDecisoesDoArt71 : Bool) (hoje : Date) : Bool :=
  requerimento.any fun pedido =>
    decide (pedido ≤ hoje) &&
      (decididoAFavor vistoria hoje ||
        (!faltamDecisoesDoArt71 &&
          emFalta (fimDiasUteis pedido 30) hoje (vistoria.map (·.data))))

/-- Requesting the vistoria is not enough: until the 30 days have passed, the cell stays shut. -/
theorem requerer_vistoria_nao_basta (pedido hoje : Date) (faltam : Bool)
    (h : ¬ fimDiasUteis pedido 30 < hoje) :
    podeExplorarNovaCelula (some pedido) none faltam hoje = false := by
  simp [podeExplorarNovaCelula, decididoAFavor, emFalta, h]

/-- Requested on 2 March 2026, the 30 working days end on 14 April. -/
example :
    fimDiasUteis ⟨2026, 3, 2⟩ 30 = ⟨2026, 4, 14⟩ ∧
    [14, 15].map (fun d => podeExplorarNovaCelula (some ⟨2026, 3, 2⟩) none false ⟨2026, 4, d⟩) =
      [false, true] := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo2] art. 17 n.º 3 b), n.º 4 e n.º 5 (vigor 2024-03-27). Construction
of a new, already licensed cell: after declaring the start, the operator may build once 20 working
days pass with no pronouncement, or on a pronouncement that does not obstruct, or whose obstruction
has no change requiring licensing to rest on (n.º 4). -/
def podeIniciarConstrucaoCelula (declaracao : Option Date)
    (haAlteracoesQueExigemLicenciamento : Bool) (pronuncia : Option Resposta) (hoje : Date) :
    Bool :=
  declaracao.any fun dia =>
    decide (dia ≤ hoje) &&
      (emFalta (fimDiasUteis dia 20) hoje (pronuncia.map (·.data)) ||
        pronuncia.any fun p =>
          decide (p.data ≤ hoje) && (p.favoravel || !haAlteracoesQueExigemLicenciamento))

/-- An obstruction without a licensable change does not block construction (n.º 4). -/
theorem obstrucao_sem_alteracao_nao_impede (dia hoje : Date) (p : Resposta) (hdia : dia ≤ hoje)
    (hp : p.data ≤ hoje) : podeIniciarConstrucaoCelula (some dia) false (some p) hoje = true := by
  simp [podeIniciarConstrucaoCelula, hdia, hp]

/-- An obstruction made within the 20 days and grounded on a licensable change blocks
construction, whatever the time elapsed. -/
theorem obstrucao_no_prazo_com_alteracao_impede (dia hoje : Date) (p : Resposta)
    (hprazo : p.data ≤ fimDiasUteis dia 20) (hobsta : p.favoravel = false) :
    podeIniciarConstrucaoCelula (some dia) true (some p) hoje = false := by
  simp [podeIniciarConstrucaoCelula, emFalta, hprazo, hobsta]

/-- An obstruction dated after the 20 days does not undo the permission already had. -/
theorem obstrucao_tardia_nao_desfaz (dia hoje : Date) (p : Resposta) (alteracoes : Bool)
    (hdia : dia ≤ hoje) (htarde : ¬ p.data ≤ fimDiasUteis dia 20)
    (hpassou : fimDiasUteis dia 20 < hoje) :
    podeIniciarConstrucaoCelula (some dia) alteracoes (some p) hoje = true := by
  simp [podeIniciarConstrucaoCelula, emFalta, hdia, htarde, hpassou]

/-- Declared on 2 March 2026, the 20 working days end on 30 March: silence lets the operator build
from the 31st. -/
example :
    fimDiasUteis ⟨2026, 3, 2⟩ 20 = ⟨2026, 3, 30⟩ ∧
    [30, 31].map (fun d =>
      podeIniciarConstrucaoCelula (some ⟨2026, 3, 2⟩) true none ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Without a declaration of start the operator can never start construction. -/
theorem sem_declaracao_nao_inicia (a : Bool) (p : Option Resposta) (hoje : Date) :
    podeIniciarConstrucaoCelula none a p hoje = false := rfl

/-- The licence is refused whenever the binding hydric opinion is unfavourable. -/
theorem parecer_hidrico_desfavoravel_bloqueia (a b c : Bool) : licencaPodeSerConcedida a b c false = false := by
  simp [licencaPodeSerConcedida]

end Law.Acts.DL_102_D_2020.P004
