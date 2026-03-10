package com.example.demo.service;

import com.example.demo.dto.PageResult;
import com.example.demo.dto.UserResponseDTO;
import com.example.demo.entity.User;
import com.example.demo.exception.BusinessException;
import com.example.demo.mapper.UserMapper;
import com.example.demo.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final UserMapper userMapper;

    public UserResponseDTO getUserById(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new BusinessException("用戶ID: " + id + " 不存在", 404));
        return userMapper.toDTO(user);
    }

    public User getUserByUsername(String username) {
        return userRepository.findByUsername(username)
                .orElseThrow(() -> new BusinessException("用戶: " + username + " 不存在", 404));
    }

    public void checkUserExists(String username) {
        if (userRepository.existsByUsername(username)) {
            throw new BusinessException("用戶名已存在", 400);
        }
    }

    public PageResult<UserResponseDTO> getAllUser(Pageable pageable) {
        Page<User> page = userRepository.findAll(pageable);
        Page<UserResponseDTO> dtoPage = page.map(userMapper::toDTO);
        return PageResult.of(dtoPage);
    }
}
