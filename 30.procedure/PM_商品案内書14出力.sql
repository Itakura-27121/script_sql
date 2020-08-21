if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_商品案内書14出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_商品案内書14出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_商品案内書14出力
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
 *	関数名		: dbo.PM_商品案内書14出力
 *	機能概要	: 商品案内書・14アイテムの出力で使用するプロシージャ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varKijunbi		: 基準日
 *				: varKaikeiTani		: 会計単位
 *				: varJICode			: JIコード
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 13.10.31 新規作成 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修(JIIデータ無しかつ国分データ有り商品の出力に対応) by 藤本
 *				: Rev 17.10.5  No.17_050 縦横高さをケース単位表示からバラ単位表示に変更・ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *				: Rev 17.11.21 No.17_065 「入数」項目を追加 by 矢俣
 *  			: Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.8.21  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応 by 鈴木
 ************************************************************************/

	SELECT
		CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名]
		,[MNT_DFS画像PATH].[画像保存path]	AS [商品イメージ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '年' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '月' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) + '日' Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '年' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '月' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) + '日' Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[規格漢字] END AS [規格]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,[M_DFS商品情報_基本].[内容量]) + IsNull('　' + [総内容量単位].[名称], '') ELSE convert(varchar,[UM_K商品マスタ基本属性部].[総内容量]) + IsNull(' ' + [総内容量単位].[名称], '') END AS [容量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar,([M_DFS商品情報_ITF].[パック_中装_単品入数] * [M_DFS商品情報_ITF].[ボール数])) ELSE convert(varchar,([UM_K商品マスタ基本属性部].[ボール内入数] * [UM_K商品マスタ基本属性部].[ボール数])) END
		 + '　　' + CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN convert(varchar, [M_DFS商品情報_ITF].[パック_中装_単品入数]) + '×' + convert(varchar, [M_DFS商品情報_ITF].[ボール数]) + '　(荷合せは' + convert(varchar, [M_DFS商品情報_ITF].[荷合せ数]) + ')' ELSE convert(varchar, [UM_K商品マスタ基本属性部].[ボール内入数]) + '×' + convert(varchar, [UM_K商品マスタ基本属性部].[ボール数]) + '　(荷合せは' + convert(varchar, [UM_K商品マスタ基本属性部].[荷合せ数]) + ')' END AS [入数_荷姿]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CASE WHEN (isnull([M_DFS商品情報_基本].[商品サイズ_奥行],  0) = 0 and  isnull([M_DFS商品情報_基本].[商品サイズ_幅],  0) = 0 and  isnull([M_DFS商品情報_基本].[商品サイズ_高さ],0) = 0) THEN '' ELSE convert(varchar,[M_DFS商品情報_基本].[商品サイズ_奥行]) + ' × ' + convert(varchar,[M_DFS商品情報_基本].[商品サイズ_幅]) + ' × ' + convert(varchar,[M_DFS商品情報_基本].[商品サイズ_高さ]) END ELSE CASE WHEN (isnull([UM_K商品マスタ基本属性部].[バラ縦寸法],  0) = 0 and  isnull([UM_K商品マスタ基本属性部].[バラ横寸法],  0) = 0 and  isnull([UM_K商品マスタ基本属性部].[バラ高さ寸法],0) = 0) THEN '' ELSE convert(varchar,[UM_K商品マスタ基本属性部].[バラ縦寸法]) + ' × ' + convert(varchar,[UM_K商品マスタ基本属性部].[バラ横寸法]) + ' × ' + convert(varchar,[UM_K商品マスタ基本属性部].[バラ高さ寸法]) END END AS [縦横高さ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN '' ELSE [UM_K商品マスタ基本属性部].[国分商品コード] END	AS [KK商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [JANコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [ITFコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN ([M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法] IS NULL OR [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法] = '') THEN '' ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法]) + '　' END) + CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
			 ELSE (CASE WHEN ([UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法] IS NULL OR [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法] = '') THEN '' ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法]) + '　' END) + CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分]) 
			 END AS [品質管理表示]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') <= @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価]) + '円(税別)'
						ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') > @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
							THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価]) + '円(税別)'
							ELSE CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日], '') <= @varKijunbi)
								THEN CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格]) + '円(税別)'
								END
								ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格]) + '円(税別)'
								END
							END
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格'
							ELSE CASE WHEN (ISNULL([M_DFS商品情報_酒類_調理_価格].[新価格適用日], '') <= @varKijunbi)
								THEN dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格]) + '円' + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格本体総額区分] = '1' THEN '(税込)' ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格本体総額区分] = '2' THEN '(税別)' ELSE '' END END
								ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[旧小売価格]) + '円' + CASE WHEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格本体総額区分] = '1' THEN '(税込)' ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格本体総額区分] = '2' THEN '(税別)' ELSE '' END END
							END
						END
					END
				END
		END AS [定番売価]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END	AS [配送ロット]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品特徴_フル] ELSE CASE WHEN [UM_K商品マスタ営業用属性部].[メーカー商品コメント] IS NULL OR [UM_K商品マスタ営業用属性部].[メーカー商品コメント]='' THEN [UM_K商品マスタ営業用属性部].[MD商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] END END	AS [商品コメント]
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分
		,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	          THEN ''
	          ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varKijunbi,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	       END AS 消費税率

	FROM WM_DFS検索結果 
		LEFT JOIN [UM_K会計単位マスタ] 
			   ON [UM_K会計単位マスタ].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K会計単位マスタ].[会計単位] = @varKaikeiTani
		LEFT JOIN [UM_K商品マスタ基本属性部]
			   ON [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ基本属性部].[グループコード] = [UM_K会計単位マスタ].[グループコード]
			  AND [UM_K商品マスタ基本属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		
		LEFT JOIN M_DFS商品情報_基本 ON
			(M_DFS商品情報_基本.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFS画像PATH ON
			MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
			AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_ITF ON
			(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 総内容量単位 ON
			(総内容量単位.システム識別 = 'F'
			AND 総内容量単位.識別CD = 0
			AND 総内容量単位.項目番号 = 25
			AND 総内容量単位.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_基本.内容量単位コード ELSE UM_K商品マスタ基本属性部.総内容量単位コード END)

		LEFT JOIN UM_K商品マスタ営業用属性部 ON
			(UM_K商品マスタ営業用属性部.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K商品マスタ営業用属性部.JIコード = UM_K商品マスタ基本属性部.JIコード)

		LEFT JOIN [M_DFS商品情報_品質_詳細1]
			   ON [M_DFS商品情報_品質_詳細1].[JIコード] = [WM_DFS検索結果].[JIコード]
			   
		LEFT JOIN [UM_K商品マスタ仕入先別属性部]
			   ON [UM_K商品マスタ仕入先別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ仕入先別属性部].[会計単位] = @varKaikeiTani
			  AND [UM_K商品マスタ仕入先別属性部].[仕入先CD] = @varShiiresakiCd
			  
		LEFT JOIN [M_DFS商品情報_酒類_調理_価格]
		  ON [M_DFS商品情報_酒類_調理_価格].[JIコード] = [WM_DFS検索結果].[JIコード]
		  
		LEFT JOIN [M_DFS商品情報_検索]
		  ON [M_DFS商品情報_検索].[JIコード] = [WM_DFS検索結果].[JIコード]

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
