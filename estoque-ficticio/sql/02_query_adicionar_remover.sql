EXECUTE NAGP_ALT_PRODFICTICIO(:NR1, :LS1, :LS2);
select case when (select count(1) from MAP_PRODUTO X where X.SEQPRODUTO = :NR1) = 1
then 'Produto ' || case when :LS2 = 'Inserir' then 'inserido' else 'removido' end || ' com sucesso'
else 'Codigo nao existe' end RESULTADO
from dual
