if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_納品明細書k_通常伝票]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VJ_納品明細書k_通常伝票]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
/************************************************************************
 *  オブジェクト: [VJ_納品明細書k_通常伝票]
 *  備考        : [SVJ_納品明細書k_通常伝票]の全項目と、tjr080k.xmlでの帳票出力に必要なその他の項目をすべて含む
 *                [SVJ_納品明細書k_通常伝票]の作成日時とSESSIONIDで絞り込んで利用すること。
 *                電子帳簿保存に伝票が存在した場合は、電子帳簿を取得する
 *                ※[SVJ_納品明細書k_通常伝票]のテーブル定義に変更があった場合、スクリプトを再実行する必要があることに注意。
 *  更新履歴    : Rev 19.8.22  No.18_015 軽減税率対応(s-57) by 松尾
 *              : Rev 24.11.14 V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257） by 山下
 ************************************************************************/

CREATE     VIEW VJ_納品明細書k_通常伝票
AS

SELECT [SVJ_納品明細書k_通常伝票].*
      ,CASE WHEN ISNULL([MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業優先ﾌﾗｸﾞ]) = '1' AND ISNULL([MST_FCｵｰﾅｰ企業CD],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業CD]) <> '0' 
            THEN ISNULL([MST_FCｵｰﾅｰ企業CD],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業CD])
            ELSE CASE WHEN DATALENGTH(ISNULL(ISNULL([MST_企業名],[M_取引設定].[企業表示名称]), '')) <> 0
                      THEN 0
                      ELSE [SVJ_納品明細書k_通常伝票].[企業CD]
                 END
       END AS 表示企業CD
      ,CASE WHEN ISNULL([MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業優先ﾌﾗｸﾞ]) = '1' AND ISNULL([MST_FCｵｰﾅｰ企業CD],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業CD]) <> '0' 
            THEN CASE WHEN ISNULL(ISNULL([MST_FCｵｰﾅｰ企業名],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業名]), '') <> ''
                      THEN ISNULL([MST_FCｵｰﾅｰ企業名],[SVJ_納品明細書k_通常伝票].[FCｵｰﾅｰ企業名])
                      ELSE ISNULL([MST_企業名],
					       CASE WHEN DATALENGTH(ISNULL([M_取引設定].[企業表示名称], '')) <> 0
                                THEN [M_取引設定].[企業表示名称]
                                ELSE [SVJ_納品明細書k_通常伝票].[企業名]
                           END)
                 END
            ELSE ISNULL([MST_企業名],
			     CASE WHEN DATALENGTH(ISNULL([M_取引設定].[企業表示名称], '')) <> 0
                      THEN [M_取引設定].[企業表示名称]
                      ELSE [企業名]
                 END) 
       END AS 表示企業名
      ,CASE WHEN DATALENGTH(ISNULL([M_取引設定].[自社表示名称], '')) <> 0
            THEN 0
            ELSE [SVJ_納品明細書k_通常伝票].[仕入先CD]
       END AS 表示仕入先CD
      ,ISNULL([MST_仕入先名],
	   CASE WHEN DATALENGTH(ISNULL([M_取引設定].[自社表示名称], '')) <> 0
            THEN [M_取引設定].[自社表示名称]
            ELSE [SVJ_納品明細書k_通常伝票].[仕入先名]
       END) AS 表示仕入先名
      ,ISNULL([M_取引設定].[自社表示区分], 1) AS 自社表示区分
      ,ISNULL([M_取引設定].[企業表示区分], 1) AS 企業表示区分
  FROM SVJ_納品明細書k_通常伝票 WITH(NOLOCK)
  LEFT JOIN [M_取引設定] WITH(NOLOCK)
    ON [M_取引設定].[企業CD]   = [SVJ_納品明細書k_通常伝票].[企業CD]
   AND [M_取引設定].[仕入先CD] = [SVJ_納品明細書k_通常伝票].[仕入先CD]
  LEFT JOIN [J_電子帳簿データHF_納品明細書_仕入先] WITH(NOLOCK)
    ON [J_電子帳簿データHF_納品明細書_仕入先].[企業CD]   = [SVJ_納品明細書k_通常伝票].[企業CD]
   AND [J_電子帳簿データHF_納品明細書_仕入先].[企業伝票番号] = [SVJ_納品明細書k_通常伝票].[伝票番号]
 WHERE [SVJ_納品明細書k_通常伝票].[選択ﾌﾗｸﾞ]  = 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

