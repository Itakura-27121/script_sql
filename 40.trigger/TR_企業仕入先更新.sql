SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_企業仕入先更新
GO


CREATE  TRIGGER TR_企業仕入先更新
ON 	M_企業仕入先
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_企業仕入先更新
■	機能概要	:	M_企業仕入先変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2007/04/16 	新規作成 by 山村
■			    : 	2010/12/14 	買掛締承認区分、食材自動承認区分を追加 by 神田
■			    : 	2011/04/04 	ﾏｽﾀ単価自動反映区分 by 西野
■			    : 	2012/02/17 	支払区分 by 東嶋
■			    : 	2015/11/10 	各区分追加 by 末永
■			    : 	18.12.3 No.18_041  食材マスタ関連機能改修(s-715,s-756,s-798,s-797,s-802,s-847,s-859,s-873) by 藤本
■			    : 	No.18_050 軽減税率対応(s-57) by 鈴木
■			    : 	Rev 20.3.10  No.114 企業仕入先マスタの更新ログについて(help-5347) by 吉村み
■			    : 	Rev 22.5.26  V2A9-300 ファームバンキング対応(s-1133) by 川上
■			    : 	Rev 23.4.14  V2A9-488 トーホー様買掛システム（1次フェーズ） by 徳永
■              :   Rev 23.6.12  V2A9-464 適格請求書事業者管理機能の追加（s-1213） by 吉田
■              :   Rev 24.2.9   V2A9-861 トーホー様買掛システム（2次フェーズ）（s-1263） by 鈴木
■              :   Rev 24.02.19 V2A9-935 適格請求書発行事業者情報 登録仕様の変更（s-1285）by メーダーヴィ
■              :   Rev 24.2.26 V2A9-949 請求書システムへのマスタ同期（s-1286） by 鶴丸
■              :   Rev 24.6.13 V2A9-1000 調整伝票における科目CD、部門CD指定の件（s-1308） by 山下
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

	SET @Kigyo = Null
	
	SELECT @Kigyo = DELETED.企業CD 
		FROM DELETED LEFT JOIN INSERTED
		ON DELETED.企業CD = INSERTED.企業CD
		AND DELETED.仕入先CD = INSERTED.仕入先CD
		WHERE DELETED.企業CD <> INSERTED.企業CD
		OR DELETED.発注締時間 <> INSERTED.発注締時間
		OR DELETED.締日 <> INSERTED.締日
		OR DELETED.支払ｻｲﾄ <> INSERTED.支払ｻｲﾄ
		OR DELETED.支払日 <> INSERTED.支払日
		OR DELETED.支払方法 <> INSERTED.支払方法
		OR DELETED.合計端数桁数 <> INSERTED.合計端数桁数
		OR DELETED.合計端数処理区分 <> INSERTED.合計端数処理区分
		OR DELETED.消費税区分 <> INSERTED.消費税区分
		OR DELETED.消費税計算区分 <> INSERTED.消費税計算区分
		OR DELETED.消費税端数桁数 <> INSERTED.消費税端数桁数
		OR DELETED.消費税端数処理区分 <> INSERTED.消費税端数処理区分
		OR DELETED.支払通知書明細区分 <> INSERTED.支払通知書明細区分	
		OR DELETED.相場品使用区分 <> INSERTED.相場品使用区分	
		OR DELETED.伝票制御区分 <> INSERTED.伝票制御区分	
		OR DELETED.買掛締承認区分 <> INSERTED.買掛締承認区分	
		OR DELETED.食材自動承認区分 <> INSERTED.食材自動承認区分	
		OR DELETED.ﾏｽﾀ単価自動反映区分 <> INSERTED.ﾏｽﾀ単価自動反映区分
		OR INSERTED.企業CD IS NULL
		OR DELETED.支払区分 <> INSERTED.支払区分
        OR DELETED.OBﾒﾝﾃ区分 <> INSERTED.OBﾒﾝﾃ区分
        OR DELETED.承認２重化使用ﾌﾗｸﾞ <> INSERTED.承認２重化使用ﾌﾗｸﾞ
        OR DELETED.調整伝票出力店舗 <> INSERTED.調整伝票出力店舗
        OR DELETED.調整伝票出力部門 <> INSERTED.調整伝票出力部門
        OR DELETED.調整伝票出力科目 <> INSERTED.調整伝票出力科目
        OR DELETED.発注未使用区分 <> INSERTED.発注未使用区分
        OR DELETED.店舗単価強制自動反映区分 <> INSERTED.店舗単価強制自動反映区分
        OR DELETED.伝票単価制御区分 <> INSERTED.伝票単価制御区分
        OR DELETED.食材自動切換区分 <> INSERTED.食材自動切換区分
        OR DELETED.諸口企業食材CD取扱区分 <> INSERTED.諸口企業食材CD取扱区分
        OR DELETED.諸口企業食材CD <> INSERTED.諸口企業食材CD
        OR DELETED.新規伝票登録制御区分 <> INSERTED.新規伝票登録制御区分
        OR DELETED.仕入先使用食材設定可否区分 <> INSERTED.仕入先使用食材設定可否区分
        OR DELETED.食材承認ルート使用有無区分 <> INSERTED.食材承認ルート使用有無区分
        OR DELETED.割戻設定使用区分 <> INSERTED.割戻設定使用区分
		OR DELETED.消費税計算方法切替月度 <> INSERTED.消費税計算方法切替月度
		OR DELETED.消費税計算方法区分 <> INSERTED.消費税計算方法区分
		OR DELETED.適格請求書発行事業者登録番号出力区分 <> INSERTED.適格請求書発行事業者登録番号出力区分
		OR DELETED.企業発行適格請求書_仕入先登録番号 <> INSERTED.企業発行適格請求書_仕入先登録番号
		OR DELETED.企業発行適格請求書_事業者区分 <> INSERTED.企業発行適格請求書_事業者区分
		OR DELETED.企業発行適格請求書_税額算定区分 <> INSERTED.企業発行適格請求書_税額算定区分
		OR DELETED.企業発行適格請求書_事業者登録番号出力適用日 <> INSERTED.企業発行適格請求書_事業者登録番号出力適用日
		OR DELETED.企業発行適格請求書_確認メッセージ <> INSERTED.企業発行適格請求書_確認メッセージ
		OR DELETED.店舗仕入単価設定区分 <> INSERTED.店舗仕入単価設定区分
		OR DELETED.残高管理区分 <> INSERTED.残高管理区分
		OR DELETED.科目違い伝票登録否認区分 <> INSERTED.科目違い伝票登録否認区分
		OR DELETED.検品制御区分 <> INSERTED.検品制御区分
		OR DELETED.全銀フォーマット手数料区分 <> INSERTED.全銀フォーマット手数料区分
		OR DELETED.店舗毎単価使用区分 <> INSERTED.店舗毎単価使用区分
		OR DELETED.ﾄｰﾎｰ発注グループ利用フラグ <> INSERTED.ﾄｰﾎｰ発注グループ利用フラグ
		OR DELETED.請求システム出力区分 <> INSERTED.請求システム出力区分
		OR DELETED.請求出力計算設定権限区分 <> INSERTED.請求出力計算設定権限区分
		OR DELETED.企業発行適格請求書_新事業者区分開始日 <> INSERTED.企業発行適格請求書_新事業者区分開始日
		OR DELETED.企業発行適格請求書_新事業者区分 <> INSERTED.企業発行適格請求書_新事業者区分
		OR DELETED.企業発行適格請求書_新税額算定区分 <> INSERTED.企業発行適格請求書_新税額算定区分
	
	IF @Kigyo IS NOT Null
	BEGIN
		INSERT INTO M_履歴_企業仕入先
			(企業CD,仕入先CD,仕入先略称,取引銀行CD,取引銀行支店CD,預金種別,口座番号,口座名,発注締時間,締日,支払ｻｲﾄ
			,支払日,支払方法,合計端数桁数,合計端数処理区分,消費税区分,消費税計算区分,消費税端数桁数,消費税端数処理区分
			,発注区分,支払通知書明細区分,相場品使用区分,業者委任ﾌﾗｸﾞ,自社仕入先CD,伝票制御区分,買掛締承認区分,食材自動承認区分
            ,ﾏｽﾀ単価自動反映区分,支払区分,OBﾒﾝﾃ区分,承認２重化使用ﾌﾗｸﾞ,調整伝票出力店舗,調整伝票出力部門,調整伝票出力科目,発注未使用区分,店舗単価強制自動反映区分
            ,伝票単価制御区分,食材自動切換区分,諸口企業食材CD取扱区分,諸口企業食材CD,新規伝票登録制御区分,仕入先使用食材設定可否区分
			,食材承認ルート使用有無区分,割戻設定使用区分,消費税計算方法切替月度,消費税計算方法区分,適格請求書発行事業者登録番号出力区分
			,企業発行適格請求書_仕入先登録番号,企業発行適格請求書_事業者区分,企業発行適格請求書_税額算定区分,企業発行適格請求書_事業者登録番号出力適用日,企業発行適格請求書_確認メッセージ,店舗仕入単価設定区分,残高管理区分,科目違い伝票登録否認区分
			,検品制御区分,全銀フォーマット手数料区分,店舗毎単価使用区分,ﾄｰﾎｰ発注グループ利用フラグ,請求システム出力区分,請求出力計算設定権限区分,企業発行適格請求書_新事業者区分開始日,企業発行適格請求書_新事業者区分,企業発行適格請求書_新税額算定区分,ﾕｰｻﾞID,更新日付)
		SELECT 企業CD,仕入先CD,仕入先略称,取引銀行CD,取引銀行支店CD,預金種別,口座番号,口座名,発注締時間,締日,支払ｻｲﾄ
			,支払日,支払方法,合計端数桁数,合計端数処理区分,消費税区分,消費税計算区分,消費税端数桁数,消費税端数処理区分
			,発注区分,支払通知書明細区分,相場品使用区分,業者委任ﾌﾗｸﾞ,自社仕入先CD,伝票制御区分,買掛締承認区分,食材自動承認区分
            ,ﾏｽﾀ単価自動反映区分,支払区分,OBﾒﾝﾃ区分,承認２重化使用ﾌﾗｸﾞ,調整伝票出力店舗,調整伝票出力部門,調整伝票出力科目,発注未使用区分,店舗単価強制自動反映区分
            ,伝票単価制御区分,食材自動切換区分,諸口企業食材CD取扱区分,諸口企業食材CD,新規伝票登録制御区分,仕入先使用食材設定可否区分
			,食材承認ルート使用有無区分,割戻設定使用区分,消費税計算方法切替月度,消費税計算方法区分,適格請求書発行事業者登録番号出力区分
			,企業発行適格請求書_仕入先登録番号,企業発行適格請求書_事業者区分,企業発行適格請求書_税額算定区分,企業発行適格請求書_事業者登録番号出力適用日,企業発行適格請求書_確認メッセージ,店舗仕入単価設定区分,残高管理区分,科目違い伝票登録否認区分
			,検品制御区分,全銀フォーマット手数料区分,店舗毎単価使用区分,ﾄｰﾎｰ発注グループ利用フラグ,請求システム出力区分,請求出力計算設定権限区分,企業発行適格請求書_新事業者区分開始日,企業発行適格請求書_新事業者区分,企業発行適格請求書_新税額算定区分,ﾕｰｻﾞID,更新日付
		FROM DELETED
	END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

