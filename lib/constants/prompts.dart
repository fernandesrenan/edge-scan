/// Prompts shared between the scenario screens and the benchmark screen,
/// so the benchmark runs a representative real-world task.
const captionPrompt =
    'Descreva esta imagem em detalhes. Se for um produto, descreva o que é, '
    'sua condição e qualquer texto visível na embalagem. Se for um cupom '
    'fiscal, descreva o estabelecimento e o que foi comprado. Responda em '
    'português.';

const extractionPrompt =
    'Extraia os dados desta imagem de cupom fiscal ou produto e responda '
    'APENAS com um JSON válido, sem texto adicional, no seguinte formato:\n'
    '{"store": "nome da loja ou marca", "date": "data se houver", '
    '"total": valor numérico total, "items": [{"name": "nome do item", '
    '"price": valor numérico}]}\n'
    'Se algum campo não estiver visível, use null.';
