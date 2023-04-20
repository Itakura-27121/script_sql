/************************************************************************
 *  オブジェクト: [VM_店舗使用食材_単価無し]
 *  備考        : VM_店舗使用食材を元に単価情報を除去して作成
 *  更新履歴    : Rev 22.4.20 V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 by 鈴木
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VM_店舗使用食材_単価無し') and sysstat & 0xf = 2)
	drop view VM_店舗使用食材_単価無し

GO

CREATE VIEW VM_店舗使用食材_単価無し

AS

SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , M_企業食材.企業食材CD
     , M_企業食材.半製品区分
     , IsNull(M_食材店舗単価.新仕入先開始日, IsNull(M_食材地区単価.新仕入先開始日, M_企業食材.新仕入先開始日)) AS 新仕入先開始日
     , M_業者企業食材.業者CD AS 仕入先CD
     , M_業者企業食材.業者食材CD
     , M_業者企業食材.消費税区分
     , M_業者企業食材.消費税率区分
     , M_業者企業食材.新消費税区分開始日   AS 消費税新区分開始日
     , M_業者企業食材.新消費税区分         AS 消費税新区分
     , 新M_業者企業食材.業者CD             AS 新仕入先CD
     , 新M_業者企業食材.消費税区分         AS 新消費税区分
     , 新M_業者企業食材.消費税率区分       AS 新消費税率区分
     , 新M_業者企業食材.新消費税区分開始日 AS 新消費税新区分開始日
     , 新M_業者企業食材.新消費税区分       AS 新消費税新区分
  FROM M_店舗
  LEFT JOIN
       M_企業食材
    ON M_店舗.企業CD = M_企業食材.企業CD
  LEFT JOIN
       M_食材地区単価
    ON M_店舗.企業CD = M_食材地区単価.企業CD
   AND M_店舗.地区CD = M_食材地区単価.地区CD
   AND M_企業食材.企業食材CD = M_食材地区単価.企業食材CD
  LEFT JOIN
       M_食材店舗単価
    ON M_店舗.企業CD=M_食材店舗単価.企業CD
   AND M_店舗.店舗CD=M_食材店舗単価.店舗CD
   AND M_企業食材.企業食材CD=M_食材店舗単価.企業食材CD
  LEFT JOIN 
       M_業者企業食材
    ON M_業者企業食材.食材ID = IsNull(M_食材店舗単価.旧食材ID, IsNull(M_食材地区単価.旧食材ID, M_企業食材.旧食材ID))
  LEFT JOIN
       M_業者企業食材 AS 新M_業者企業食材
    ON 新M_業者企業食材.食材ID = IsNull(M_食材店舗単価.新食材ID, IsNull(M_食材地区単価.新食材ID, M_企業食材.新食材ID))
 WHERE (   (M_企業食材.半製品区分=0 AND NOT(M_業者企業食材.業者CD IS NULL AND 新M_業者企業食材.業者CD IS NULL)) 
        OR M_企業食材.半製品区分=1
       )

GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
