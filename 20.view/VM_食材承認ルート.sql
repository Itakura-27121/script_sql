--*************************************************************
--****** オブジェクト : View [VM_食材承認ルート]
--****** 更新履歴     : Rev 19.1.28 No.18_041  食材マスタ関連機能改修(s-715,s-756,s-798,s-797,s-802,s-847,s-859,s-873) 新規作成 by 藤本
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_食材承認ルート') and sysstat & 0xf = 2)
	drop view VM_食材承認ルート
GO

CREATE VIEW VM_食材承認ルート

AS

SELECT
  M_企業仕入先.仕入先CD
  , M_食材承認ルート.企業CD
  , M_食材承認ルート.食材承認ﾙｰﾄCD
  , M_食材承認ルート.食材承認ﾙｰﾄ名
  , M_食材承認ルート.初期値区分
  , M_食材承認ルート.更新日付 
FROM
  M_食材承認ルート WITH(NOLOCK)
  INNER JOIN M_企業仕入先 WITH(NOLOCK)
    ON M_企業仕入先.企業CD = M_食材承認ルート.企業CD
  LEFT JOIN ( 
    SELECT DISTINCT 企業CD , 仕入先CD 
    FROM M_食材承認ルート_仕入先 WITH (NOLOCK)
  ) 仕入先設定存在
     ON 仕入先設定存在.企業CD   = M_企業仕入先.企業CD 
    AND 仕入先設定存在.仕入先CD = M_企業仕入先.仕入先CD 
  LEFT JOIN M_食材承認ルート_仕入先 WITH (NOLOCK) 
     ON M_食材承認ルート_仕入先.企業CD        = M_企業仕入先.企業CD 
    AND M_食材承認ルート_仕入先.仕入先CD      = M_企業仕入先.仕入先CD 
    AND M_食材承認ルート_仕入先.食材承認ﾙｰﾄCD = M_食材承認ルート.食材承認ﾙｰﾄCD 
WHERE
  M_企業仕入先.食材承認ルート使用有無区分 = 1
  AND EXISTS (
  -- 食材承認ルート設定を行っている承認ルートであることが前提
    SELECT * FROM M_食材承認ルート設定 WITH(NOLOCK)
	WHERE M_食材承認ルート設定.企業CD        = M_食材承認ルート.企業CD
	  AND M_食材承認ルート設定.食材承認ﾙｰﾄCD = M_食材承認ルート.食材承認ﾙｰﾄCD
  )
  --仕入先別設定が存在する仕入先であればその設定で食材承認ルートCDを絞り込む(設定が存在しない仕入先は全ての食材承認ルートCDを出す)
  AND (M_食材承認ルート_仕入先.企業CD IS NOT NULL OR 仕入先設定存在.企業CD IS NULL)
GO

