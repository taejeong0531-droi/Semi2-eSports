package com.project2.comment;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.project2.db.Project2DB;

public class CommentDAO {

	// 특정 게시글 답글(댓글) 목록
	public List<CommentDTO> getCommentList(int boardIdx) {
		List<CommentDTO> list = new ArrayList<>();
		String sql =
				"select c.comment_idx, c.board_idx, c.member_idx, c.content, c.reg_date, " +
				"       ('익명' || c.member_idx) as anon_name " +
				"from board_comment c " +
				"where c.board_idx = ? " +
				"order by c.comment_idx asc";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, boardIdx);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					CommentDTO dto = new CommentDTO();
					dto.setCommentIdx(rs.getInt("comment_idx"));
					dto.setBoardIdx(rs.getInt("board_idx"));
					dto.setMemberIdx(rs.getInt("member_idx"));
					dto.setContent(rs.getString("content"));
					dto.setRegDate(rs.getTimestamp("reg_date"));
					dto.setWriterName(rs.getString("anon_name"));
					list.add(dto);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return list;
	}

	// 답글(댓글) 등록
	public int insertComment(CommentDTO dto) {
		String sql =
				"insert into board_comment (comment_idx, board_idx, member_idx, content, reg_date) " +
				"values (seq_comment.nextval, ?, ?, ?, sysdate)";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, dto.getBoardIdx());
			pstmt.setInt(2, dto.getMemberIdx());
			pstmt.setString(3, dto.getContent());
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 답글(댓글) 삭제
	public int deleteComment(int commentIdx) {
		String sql = "delete from board_comment where comment_idx = ?";
		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, commentIdx);
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}
}