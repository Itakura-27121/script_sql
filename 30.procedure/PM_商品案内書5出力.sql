if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_商品案内書5出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_商品案内書5出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_商品案内書5出力
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varKijunbi varchar(8)				/* 基準日 */
	,@varKaikeiTani varchar(2)			/* 会計単位 */
	,@varJICode varchar(8)				/* JIコード */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_商品案内書5出力
 *	機能概要	: 商品案内書・5アイテムの出力で使用するプロシージャ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varKijunbi		: 基準日
 *				: varKaikeiTani		: 会計単位
 *				: varJICode			: JIコード
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 11.9.20 新規作成 by 吉村
 *				: Rev 12.5.14 JIコード指定時は出力順を加味しないよう修正 by 鈴木
 *				: Rev 13.10.31 新ﾌｫｰﾏｯﾄ対応(希望小売、発売日項目追加)、画像ファイル名 取得方法変更 by tamura
 *				: Rev 17.10.5 No.17_050 ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *  			: Rev 17.11.21 No.17_065 商品情報検索システム改修_2次 by 矢俣
 *  			: Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.8.21  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応 by 鈴木
 ************************************************************************/

	SELECT
		 [WM_DFS検索結果].[JIコード] AS JIコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END AS [JANコード]
		,[MNT_DFS画像PATH].[画像保存path]	AS [外観画像]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日] = '' OR [M_DFS商品情報_基本].[メーカー終売日] > @varKijunbi) THEN '' ELSE '終売' END
			ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日] = '' OR [UM_K商品マスタ基本属性部].[終売年月日] > @varKijunbi) THEN '' ELSE '終売' END
		 END AS [終売]
		,[UM_K商品マスタ基本属性部].[国分商品コード] AS [KK商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS [保存方法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END AS [商品名]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[規格漢字] END AS [規格]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END AS [入数]
		,CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード]) AS [賞味期限]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN CAST([商品サイズ_幅] AS VARCHAR) + ' × ' + CAST([商品サイズ_高さ] AS VARCHAR) + ' × ' + CAST([商品サイズ_奥行] AS VARCHAR) + ' mm'
			ELSE CAST([バラ縦寸法] AS VARCHAR) + ' × ' + CAST([バラ横寸法] AS VARCHAR) + ' × ' + CAST([バラ高さ寸法] AS VARCHAR) + ' mm'
		END AS [商品サイズ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '年' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '月' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) + '日' Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '年' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '月' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) + '日' Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') <= @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価])
						ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') > @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
							THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価])
							ELSE CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日], '') <= @varKijunbi)
								THEN CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格])
								END
								ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格])
								END
							END
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格'
							ELSE CASE WHEN (ISNULL([M_DFS商品情報_酒類_調理_価格].[新価格適用日], '') <= @varKijunbi)
								THEN dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格])
								ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[旧小売価格])
							END
						END
					END
				END
		END AS [定番売価]
		,CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') <= @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
				THEN '円'
				ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') > @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
					THEN '円'
					ELSE CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日], '') <= @varKijunbi)
						THEN CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1' THEN '' ELSE '円' END
						ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1' THEN '' ELSE '円' END
					END
				END
			END
			ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
				THEN '円'
				ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1' THEN '' ELSE '円' END
			END
		 END AS [定番売価単位]
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分
		,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	          THEN ''
	          ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varKijunbi,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	       END AS 消費税率
	FROM [WM_DFS検索結果]
		LEFT JOIN [UM_K会計単位マスタ] 
			   ON [UM_K会計単位マスタ].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K会計単位マスタ].[会計単位] = @varKaikeiTani
		LEFT JOIN [UM_K商品マスタ基本属性部]
			   ON [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ基本属性部].[グループコード] = [UM_K会計単位マスタ].[グループコード]
			  AND [UM_K商品マスタ基本属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [UM_K商品マスタ営業用属性部]
			   ON [UM_K商品マスタ営業用属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ営業用属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K商品マスタ仕入先別属性部]
			   ON [UM_K商品マスタ仕入先別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ仕入先別属性部].[会計単位] = @varKaikeiTani
			  AND [UM_K商品マスタ仕入先別属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [M_DFS商品情報_基本]
			   ON [M_DFS商品情報_基本].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_栄養成分]
			   ON [M_DFS商品情報_品質_栄養成分].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ]
			   ON [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_詳細1]
			   ON [M_DFS商品情報_品質_詳細1].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_ITF]
			   ON [M_DFS商品情報_ITF].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [MNT_DFS画像PATH] ON
			[MNT_DFS画像PATH].[仕入先CD] = @varShiiresakiCd
			AND [WM_DFS検索結果].[JIコード] = [MNT_DFS画像PATH].[JIコード]
		LEFT JOIN [M_DFS商品情報_酒類_調理_価格]
		  ON [M_DFS商品情報_酒類_調理_価格].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [UM_K商品マスタ会計単位別属性部] 
			   ON ([UM_K商品マスタ会計単位別属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ会計単位別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ会計単位別属性部].[会計単位] = @varKaikeiTani)
	WHERE
		[SESSIONID] = @varSessionID AND
		[作成日時] = @varCreateDate AND
		[WM_DFS検索結果].[JIコード] <> '' AND
		[WM_DFS検索結果].[JIコード] = (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN [WM_DFS検索結果].[JIコード] ELSE @varJICode END) AND
		[WM_DFS検索結果].[出力順] <> (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN 0 ELSE ([WM_DFS検索結果].[出力順] + 1) END)
	ORDER BY
		[WM_DFS検索結果].[出力順]


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
