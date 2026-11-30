INSERT INTO NAGT_BASE_PRODFICTICIO (SEQPRODUTO, INTEGRACAO)
select distinct X.SEQPRODUTO, 'Backlgrs'
from NAGT_DEPARA_STOCK_IEAP X
where not exists (select 1
from NAGT_BASE_PRODFICTICIO Y
where Y.SEQPRODUTO = X.SEQPRODUTO
and Y.INTEGRACAO = 'Backlgrs');
-- mesma carga para '99Food'

-- Conferencia: base nova x DEPARA
select 'So na base nova' ONDE, X.SEQPRODUTO
from NAGT_BASE_PRODFICTICIO X
where X.INTEGRACAO = 'Backlgrs'
and not exists (select 1
from NAGT_DEPARA_STOCK_IEAP Y
where Y.SEQPRODUTO = X.SEQPRODUTO)
union all
select 'So na DEPARA' ONDE, Y.SEQPRODUTO
from NAGT_DEPARA_STOCK_IEAP Y
where not exists (select 1
from NAGT_BASE_PRODFICTICIO X
where X.SEQPRODUTO = Y.SEQPRODUTO
and X.INTEGRACAO = 'Backlgrs')
